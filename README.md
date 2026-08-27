# skills

Personal Codex skills for development workflows.

## Install

```text
npx skills install -a codex https://github.com/Ma233/skills
```

Restart Codex after installation.

## Available Skills

### `$plan-md`

Creates or maintains `plan.md` as disposable working state for one current task. It removes stale plans and history, synchronizes concrete references with the repository, and enforces a 100-line limit.

Example prompts:

```text
Use $plan-md to create a plan.md for this task and keep it current while implementing.
Use $plan-md to clean up the existing plan.md and continue from its current task.
```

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

Creates a draft GitHub pull request or updates an existing pull request without changing its draft/ready-for-review state. For an explicit PR request, it can commit relevant local changes, push the branch, and create a new PR when an earlier PR for the branch is already merged or closed.

Example prompts:

```text
Use $github-pr to create a draft PR for this branch.
Use $github-pr to update the existing draft PR for this branch.
Use $github-pr to update the existing ready-for-review PR for this branch.
```

## Requirements

- `git`
- `codex` for `$auto-review-loop`
- `gh` and `jq` for `$github-pr`

`gh` must already be authenticated before using `$github-pr`.
