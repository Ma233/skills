# skills

Codex skills for local review and GitHub PR workflows.

## Install

```text
npx skills install -a codex https://github.com/Ma233/skills
```

Restart Codex after installation.

## Available Skills

### `$auto-review-loop`

Repeatedly runs local `codex review` against the remote `main` or `master` branch, fixes valid findings, verifies the changes, and stops when there is no actionable feedback or human input is needed.

Example prompts:

```text
Use $auto-review-loop to review this branch and fix valid findings.
Use $auto-review-loop to run up to 5 review rounds.
```

By default, it uses `origin/main` when available, otherwise `origin/master`.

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
