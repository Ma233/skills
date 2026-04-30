#!/usr/bin/env sh
set -eu

error() {
  echo "$*" >&2
  exit 1
}

cli_error() {
  echo "$*" >&2
  usage >&2
  exit 2
}

usage() {
  cat <<'EOF'
Usage: run_codex_review.sh [--base <ref>] [--commit <sha>] [--remote <name>] [--prompt <text>] [--title <title>] [--output <path>]

Run one local `codex review` round and save the output as a Markdown report.

When --base is omitted, the script uses <remote>/main or <remote>/master.
Use --commit to review only the changes introduced by one commit.
This runner always calls codex review with --base or --commit; --prompt is recorded in the report only.
EOF
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "$1 is required but not found in PATH" >&2
    exit 127
  fi
}

try_fetch_base_candidates() {
  remote_name="$1"

  git fetch --quiet "$remote_name" main:refs/remotes/"$remote_name"/main 2>/dev/null || true
  git fetch --quiet "$remote_name" master:refs/remotes/"$remote_name"/master 2>/dev/null || true
}

resolve_remote_base() {
  remote_name="$1"
  remote_head="$(git symbolic-ref --quiet --short refs/remotes/"$remote_name"/HEAD 2>/dev/null || true)"

  case "$remote_head" in
    "$remote_name/main"|"$remote_name/master")
      printf '%s\n' "$remote_head"
      return 0
      ;;
  esac

  if git show-ref --verify --quiet refs/remotes/"$remote_name"/main; then
    printf '%s\n' "$remote_name/main"
    return 0
  fi

  if git show-ref --verify --quiet refs/remotes/"$remote_name"/master; then
    printf '%s\n' "$remote_name/master"
    return 0
  fi

  return 1
}

try_fetch_explicit_remote_base() {
  explicit_base="$1"

  case "$explicit_base" in
    */*)
      remote_name="${explicit_base%%/*}"
      remote_branch="${explicit_base#*/}"
      ;;
    *)
      return 0
      ;;
  esac

  if git remote get-url "$remote_name" >/dev/null 2>&1; then
    git fetch --quiet "$remote_name" "$remote_branch":refs/remotes/"$remote_name"/"$remote_branch" 2>/dev/null || true
  fi
}

remote="origin"
base=""
commit=""
prompt=""
title=""
output=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --base)
      [ "$#" -ge 2 ] || cli_error "Missing value for --base"
      base="$2"
      shift 2
      ;;
    --commit)
      [ "$#" -ge 2 ] || cli_error "Missing value for --commit"
      commit="$2"
      shift 2
      ;;
    --remote)
      [ "$#" -ge 2 ] || cli_error "Missing value for --remote"
      remote="$2"
      shift 2
      ;;
    --prompt)
      [ "$#" -ge 2 ] || cli_error "Missing value for --prompt"
      prompt="$2"
      shift 2
      ;;
    --title)
      [ "$#" -ge 2 ] || cli_error "Missing value for --title"
      title="$2"
      shift 2
      ;;
    --output)
      [ "$#" -ge 2 ] || cli_error "Missing value for --output"
      output="$2"
      shift 2
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      cli_error "Unknown argument: $1"
      ;;
  esac
done

require_command codex
require_command git

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  error "run_codex_review.sh must be run inside a git worktree"
fi

if [ -n "$base" ] && [ -n "$commit" ]; then
  error "Use either --base or --commit, not both"
fi

if [ -n "$commit" ]; then
  if ! git rev-parse --verify --quiet "$commit^{commit}" >/dev/null 2>&1; then
    error "Git commit '$commit' does not resolve to a commit"
  fi
elif [ -n "$base" ]; then
  try_fetch_explicit_remote_base "$base"
  if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null 2>&1; then
    if git remote get-url "$remote" >/dev/null 2>&1; then
      git fetch --quiet "$remote" "$base":refs/remotes/"$remote"/"$base" 2>/dev/null || true
      if git rev-parse --verify --quiet "$remote/$base^{commit}" >/dev/null 2>&1; then
        base="$remote/$base"
      else
        git fetch --quiet --tags "$remote" 2>/dev/null || true
      fi
    fi
  fi
  if ! git rev-parse --verify --quiet "$base^{commit}" >/dev/null 2>&1; then
    error "Git base '$base' does not resolve to a commit"
  fi
else
  if ! git remote get-url "$remote" >/dev/null 2>&1; then
    error "Git remote '$remote' does not exist"
  fi

  try_fetch_base_candidates "$remote"
  base="$(resolve_remote_base "$remote" || true)"
  [ -n "$base" ] || error "Unable to find $remote/main or $remote/master"
fi

if [ -z "$output" ]; then
  mkdir -p .codex/auto-review-loop
  output=".codex/auto-review-loop/review-$(date -u '+%Y%m%dT%H%M%SZ').md"
else
  mkdir -p "$(dirname "$output")"
fi

set -- codex review
if [ -n "$commit" ]; then
  set -- "$@" --commit "$commit"
  target_label="commit $commit"
else
  set -- "$@" --base "$base"
  target_label="base $base"
fi

if [ -n "$title" ]; then
  set -- "$@" --title "$title"
fi

prompt_recorded_only="false"
if [ -n "$prompt" ]; then
  prompt_recorded_only="true"
fi

tmp_output="$(mktemp)"
tmp_error="$(mktemp)"
cleanup() {
  rm -f "$tmp_output" "$tmp_error"
}
trap cleanup EXIT HUP INT TERM

exit_code=0
if "$@" >"$tmp_output" 2>"$tmp_error"; then
  :
else
  exit_code="$?"
fi

{
  printf '# Codex Review Round\n\n'
  printf -- '- Target: `%s`\n' "$target_label"
  if [ -n "$prompt" ]; then
    printf -- '- Prompt: `%s`\n' "$prompt"
    printf -- '- Prompt passed to codex review: `%s`\n' "$([ "$prompt_recorded_only" = "true" ] && printf false || printf true)"
  fi
  printf -- '- Command: `'
  printf '%s' "$1"
  shift
  for arg in "$@"; do
    printf ' %s' "$arg"
  done
  printf '`\n'
  printf -- '- Collected at: `%s`\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  printf -- '- Local branch: `%s`\n' "$(git branch --show-current 2>/dev/null || true)"
  printf -- '- Local head: `%s`\n' "$(git rev-parse --short HEAD 2>/dev/null || true)"
  printf -- '- Exit code: `%s`\n' "$exit_code"
  printf '\n## Local Worktree\n\n'
  printf '```text\n'
  git status --short
  printf '```\n'
  printf '\n## Review Output\n\n'
  printf '```text\n'
  cat "$tmp_output"
  printf '\n```\n'
  if [ -s "$tmp_error" ]; then
    printf '\n## Review Stderr\n\n'
    printf '```text\n'
    cat "$tmp_error"
    printf '\n```\n'
  fi
} >"$output"

printf '%s\n' "$output"
exit "$exit_code"
