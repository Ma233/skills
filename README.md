# skills

Codex skills for local review and GitHub PR workflows.

## Install

```text
npx skills install -a codex https://github.com/Ma233/skills
```

Restart Codex after installation.

## Available Skills

### `$auto-review-loop`

Repeatedly runs local `codex review`, fixes valid findings, verifies the changes, and stops when there is no actionable feedback, no loop progress, or human input is needed.

By default, it reviews against `origin/main` when available, otherwise `origin/master`. You can also ask it to review against a specific base, such as a branch, tag, locally available commit SHA, `HEAD~1`, or the SHA before the latest commit. For auto-fix loops, prefer a base target over a fixed commit target so worktree fixes are included in the next review round.

Example prompts:

```text
Use $auto-review-loop to review this branch and fix valid findings.
Use $auto-review-loop to run up to 5 review rounds.
Use $auto-review-loop to review changes since HEAD~1 and fix valid findings.
Use $auto-review-loop to review changes since <sha-before-latest-commit>.
```

### `$github-pr`

Creates or reuses a draft GitHub pull request for the current branch. It can commit relevant local changes, push the branch, and open the draft PR when needed.

Example prompts:

```text
Use $github-pr to create a draft PR for this branch.
Use $github-pr to commit my current changes, push, and open a draft PR.
```

## Requirements

- `git`
- `codex` for `$auto-review-loop`
- `gh` and `jq` for `$github-pr`

`gh` must already be authenticated before using `$github-pr`.
