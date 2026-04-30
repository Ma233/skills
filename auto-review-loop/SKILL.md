---
name: auto-review-loop
description: Repeatedly run the local Codex review command, classify findings, apply valid fixes, verify them, and stop when there are no actionable findings or human judgment is required.
---

# Auto Review Loop

Use this skill when the user wants Codex to keep running the local `codex review` command, decide whether the review findings are valid, fix valid findings, and repeat until the loop is complete or blocked.

## Quick start

Use the bundled runner script for review rounds. Do not hand-roll the `codex review` invocation unless the script is missing or cannot run in the current environment.

```bash
SKILL_ROOT="<absolute-path-to-this-skill>"
SCRIPT="$SKILL_ROOT/scripts/run_codex_review.sh"
"$SCRIPT" [--remote <name>] [--prompt <text>] [--title <title>] [--output <path>]
```

Default loop limit: 5 rounds unless the user explicitly requests another limit.

## Workflow

1. Inspect repository state with `git status --short`.
2. Run `scripts/run_codex_review.sh` to capture one `codex review --base <remote/main-or-master>` round into `.codex/auto-review-loop/`.
   - The default remote is `origin`.
   - The script fetches and selects `origin/main` or `origin/master`, preferring the remote default branch when it is one of those names and otherwise preferring `main` over `master`.
3. Classify every new finding:
   - `valid`: demonstrable bug, failing test, type error, security issue, broken contract, missing required behavior, or clear maintainability issue.
   - `invalid`: already fixed, contradicted by code/tests, outside the selected diff, subjective preference without project backing, or based on a mistaken reading of the code.
   - `needs-human`: ambiguous product behavior, architecture tradeoff, destructive migration, public API decision, unclear reviewer intent, or change requiring credentials/secrets.
4. If any `needs-human` item exists, stop and report the decision points.
5. For `valid` items, edit the code using existing project conventions. Keep fixes scoped to the reviewed change.
6. Run the narrowest meaningful verification first, then broader tests when the touched surface is shared.
7. Re-run against the same remote `main` or `master` base and repeat until there are no new valid findings or the max round limit is reached.

## Rules

- Never loop without a maximum round count.
- Do not auto-fix comments that require product, security, legal, or architectural judgment.
- Do not dismiss review findings silently. Report invalid findings with a short reason.
- If the same valid finding remains after two attempted fixes, stop and ask for human input.
- Preserve unrelated worktree changes and keep fixes scoped to the diff against remote `main` or `master`.
- Prefer local commands from the repo (`package.json`, `Makefile`, CI config, language tooling) over invented validation commands.
- Do not commit or push unless the user explicitly requested that as part of the loop.
- When finished, summarize rounds run, findings fixed, findings rejected, verification commands, and any remaining risks.

## Output shape

Use this structure in the final response:

```text
Conclusion: <completed | needs human | stopped at round limit>
Rounds: <n>
Fixed: <short list or "none">
Rejected: <short list with reasons or "none">
Verification: <commands and results>
Review target: <remote main/master base>
```
