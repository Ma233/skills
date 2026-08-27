---
name: github-pr
description: Create or update a GitHub pull request, creating new PRs as drafts while preserving an existing PR's review state. Use only when the user explicitly asks to create, open, update, refresh, or reuse a PR; do not use for standalone review, commit, push, diff inspection, or PR-writing requests.
---

# GitHub PR

Complete the requested PR workflow end to end. Do not invoke this skill merely because opening a PR could be a useful next step.

Use the bundled script for PR lookup, creation, and metadata updates:

```bash
SKILL_ROOT="<absolute-path-to-this-skill>"
SCRIPT="$SKILL_ROOT/scripts/create_or_reuse_draft_pr.sh"
"$SCRIPT" [--branch <name>] [--repo <owner/repo>] [--base <branch>] [--title <title>] [--body <body>]
```

## Workflow

1. Inspect the current branch, worktree, commits, remote state, and open PRs.
2. Read the relevant diff and nearby code. Inspect recent PR titles to learn the repository's title style.
3. If local changes belong to the requested PR, stage and commit them with a concise message derived from the changes. If relevant and unrelated changes are mixed or the intended scope is unclear, stop and ask the user.
4. Push the committed branch. Set its upstream when needed.
5. Derive a concise title and body from the actual PR diff, explaining what changed and why it matters.
6. Run the bundled script with the chosen branch, title, and body. It updates an existing open PR for that branch without changing its draft/ready-for-review state, or creates a new draft PR when none is open.
7. Report whether the PR was created or updated, with its number and URL.

## Boundaries

- A merged or closed PR does not count as the PR to update; new committed changes may create a new PR from the branch.
- Preserve the review state of an existing open PR. Inspect whether it is draft or ready for review, and never convert a ready-for-review PR back to draft while updating it.
- Do not include, alter, or commit unrelated worktree changes.
- Do not commit or push unless needed to fulfill the user's explicit PR request.
- Do not invent a PR from an empty diff or retry when GitHub reports no commits between base and head.
- Match an established PR title style when one is clear. Write the body from code-change analysis, not a raw commit or file list.
- Use the current branch unless the user names another branch or the current branch cannot safely represent the requested change.
- Keep the final response short and operational.
