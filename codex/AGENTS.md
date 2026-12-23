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
- use `hf` cli instead of `huggingface-cli` (deprecated)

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
- save durable preferences in the narrowest applicable `AGENTS.md` or user configuration. keep temporary task constraints out of standing instructions.

## don'ts

- don't add features that weren't requested (but you can suggest them)
- don't refactor unrelated code
- don't add documentation unless asked
- never merge prs for me. this covers `gh pr merge`, the github mcp merge tool, auto-merge, and the `/merge` skill. you can open prs, push commits, and tell me they are ready to merge, but i always do the final merge myself. if you think a merge is needed, ask.

## scaling

- validate at small scale before scaling up
- run a sub-minute version first to verify the full pipeline works
- when scaling, only the scale parameter should change

## canary

- end every message with the exact line: The Red Canary
