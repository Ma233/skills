---
name: plan-md
description: Create or maintain a repository plan.md as disposable, task-scoped working state. Use when the user asks to plan through plan.md, keep plan.md current during implementation, or clean up a stale plan.md; do not use for roadmaps, design docs, changelogs, or historical records.
---

# Plan.md

Treat `plan.md` as a disposable control surface for the current task, not as project documentation or an activity log.

## Operating contract

- Do not create `plan.md` unless the user requests it or the active task already designates it as a working artifact.
- Keep exactly one current task in the file. If the active task has changed, replace the old task content instead of carrying it forward.
- Preserve only information that changes the next engineering decision: the current problem, current solution, verified trial results, and next actions.
- Delete expired facts, rejected approaches, completed actions with no remaining consequence, repeated information, narration, and low-value detail.
- Never use `plan.md` for history, status reporting, organizational theory, distant ideas, speculative generalization, or abstractions with no known caller.
- Treat repository code, tests, interfaces, and explicit user decisions as sources of truth. `plan.md` must not override them.
- Keep the entire file at or below 100 lines. This is a hard limit, not a target.

## Maintenance workflow

Whenever creating or updating `plan.md`:

1. Read the current file, then inspect the code, tests, errors, or user decisions needed to verify its concrete claims.
2. Remove stale and duplicate content before adding anything.
3. Rewrite existing statements in place. Do not append a new update that leaves an older claim elsewhere in the file.
4. Record only current state:
   - **Problem:** observable behavior, scope, and constraints relevant now.
   - **Current solution:** the chosen approach and only the decisions needed to execute it.
   - **Trial results:** verified outcomes and concise evidence; omit this section when nothing has been tried.
   - **Next actions:** incomplete, concrete actions in execution order; remove each action once completed unless its result still constrains later work.
5. Re-check every mentioned code path, symbol, interface, conclusion, and constraint. When any of them changes during the task, update or delete the corresponding statement in the same turn.
6. Count physical lines. If the file exceeds 100 lines, first delete and compress. If essential current work still does not fit, split the task into narrower tasks and keep only the active one in `plan.md`; do not expand the document or create an archive file.

Use the four headings above when they improve scanning, but omit empty sections. Prefer short statements, checklists, exact paths, and symbol names over prose. Include commands or evidence only when they are necessary to reproduce or evaluate a current result.

## Completion check

Before finishing work that used `plan.md`, verify:

- It describes the active task and chosen solution, not how the plan evolved.
- Every factual reference still matches the repository and latest user decision.
- No rejected, completed, duplicated, speculative, or ownerless content remains.
- Remaining actions are genuinely pending and have an observable completion condition.
- The file is no more than 100 lines.

If the task is complete and no next action remains, reduce `plan.md` to the minimal still-useful final state or delete it only when the user has authorized deletion. Do not preserve content merely for possible future reference.
