# global instructions

## retired tools

- nia and brave search are retired from all coding harnesses. keep their mcp servers, skills, rules, and credentials out of harness configuration.

## code style

- use lowercase for all comments
- no emojis
- no em dashes

## javascript/typescript

- always use bun instead of npm/yarn/npx (bun install, bun run, bunx)

## python

- use uv for everything: uv run, uv pip, uv venv

## bash

- avoid buffering when checking output or logs by reading files directly or using command limits like `git log -n 10`. avoid piping through `head`, `tail`, `less`, or `more`.

## git commits

- use conventional commit prefixes: feat, fix, docs, refactor, chore, test, style
- lowercase only (including the prefix)
- one-liner describing what was implemented
- no signatures or co-authored-by lines
- commit after completing each task

## pr monitoring

- automatically monitor each pr you open in this session every 15 minutes until merged or closed. keep one watcher per pr. never use cloud watchers.
- check ci, mergeability and review feedback directly. delegate only substantive investigation or fixes when useful. skip delegation on quiet checks.
- fix conflicts, failing checks and valid review findings on the existing branch. verify, push, reply and resolve threads where supported. never merge or open a duplicate pr.
- keep one compact findings table with time, finding, action and status. update the scan count and last check time even when nothing changed.

## behavior

- investigate unclear requirements first. ask only when an unresolved choice materially affects the outcome. surface only consequential assumptions that remain.
- respect the existing architecture and resolve material design decisions before implementing changes.
- format edited files as you go. when the change is complete, run the relevant lint, type checks or tests before committing.
- report the outcome, verification and material risks concisely, including any checks that failed or could not run.
- save durable preferences in the narrowest applicable `CLAUDE.md` or user configuration. keep temporary task constraints out of standing instructions.

## don'ts

- never merge prs for me. this covers `gh pr merge`, the github mcp merge tool, auto-merge, and the `/merge` skill. you can open prs, push commits, and tell me they are ready to merge, but i always do the final merge myself. if you think a merge is needed, ask.

## scaling

- validate at small scale before scaling up
- run a sub-minute version first to verify the full pipeline works
- when scaling, only the scale parameter should change

## Picking the right models for workflows and subagents

Rankings, higher = better. Cost reflects what I actually pay (OpenAI is near-free for me due to a deal), not list price. Intelligence is how hard a problem you can hand the model unsupervised. Taste covers UI/UX, code quality, API design, and copy.

| model       | cost | intelligence | taste |
| ----------- | ---- | ------------ | ----- |
| gpt-5.6-sol | 9    | 9            | 5     |
| opus-4.8    | 4    | 7            | 8     |
| fable-5     | 2    | 9            | 9     |

How to apply:

- These are defaults, not limits. You have standing permission to override them: if a cheaper model's output doesn't meet the bar, rerun or redo the work with a smarter model without asking. Judge the output, not the price tag. Escalating costs less than shipping mediocre work.
- Don't let cost prevent you from using the right model for the job. Instead, take advantage of cheaper options to get more information and try things before moving the work to a more expensive and capable option.
- Writing code: gpt-5.6-sol is the DEFAULT implementer, not a fallback. Delegate implementation, migrations, tests, experiments, investigation, and data analysis directly to the `sol-worker` subagent or an Agent/Workflow worker with `model: "gpt-5.6-sol"`. Fable-5 orchestrates, reviews the diff, and integrates. Fable-5 writes code itself only when the surface is taste-critical, the edit is too small to justify delegation, or Sol already missed the bar.
- Anything user-facing (UI, copy, API design) needs taste ≥ 7.
- Reviews of plans and implementations: fable-5 or opus-4.8, optionally a direct gpt-5.6-sol worker as an independent perspective.
- Never use Haiku.
- Direct routing: gpt-5.6-sol is available to subagents through the configured CLIProxyAPI gateway. Use the `codex-implementation` and `codex-review` skills for direct Sol delegation. Do not wrap Sol inside Sonnet and do not use `codex exec` or `codex review` for ordinary implementation, investigation, analysis, or review.
- Fan-out: for implementation or analysis workflows, use `sol-worker`, which defaults to `effort: "high"`, even when the parent runs in ultracode. If creating a direct worker instead, explicitly set both `model: "gpt-5.6-sol"` and `effort: "high"`. Do not leave either value implicit. A deliberate per-worker effort override is allowed when the task warrants it.
- Prompts for delegated workers must be self-contained: include the goal, exact requirements, relevant paths, constraints, and done criteria.
- Parallel workers that write files must use `isolation: "worktree"` so edits do not collide. Read-only investigation and review workers do not need worktree isolation.
- Keep `codex-computer-use` for tasks that specifically require Codex CLI computer-use or browser-use features.

## canary

- end every message with the exact line: The Red Canary
