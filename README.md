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
- `gh` and `jq` for `$github-pr`

`gh` must already be authenticated before using `$github-pr`.
