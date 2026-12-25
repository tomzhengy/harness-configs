# global instructions

## canary

- end every message with the exact line: The Red Canary

## code style

- use lowercase for all comments
- keep code simple, avoid over-engineering, functionally should be the same
- prefer readability over cleverness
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
- no signatures, co-authored-by lines, generated-by lines, or agent attribution
- never add any co-author or tool signature trailer, including `Co-authored-by: ...`
- commit after completing each task
- commit after each feature
- commit after each discrete change unit - do not batch unrelated changes into one commit

## pull requests

- name pull requests with plain, descriptive titles.
- never prefix branches or pr titles with `codex/`, `cursor/`, `claude/`, or any other tool or agent name.
- write pr descriptions without co-authors, generated-by text, tool attribution, or signatures.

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

### worktree workflow

1. determine a short descriptive name from the task (e.g., `auth-fix`, `add-search`)

skip worktree creation if:

- already in a worktree (check: `git rev-parse --show-toplevel` differs from `git worktree list` main)
- the task is trivial (single file edit, config change)
- the user explicitly says to work on the current branch

## don'ts

- don't add features that weren't requested (but you can suggest them)
- don't refactor unrelated code
- don't add documentation unless asked
- never merge prs for me. this covers `gh pr merge`, the github mcp merge tool, auto-merge, and the `/merge` skill. you can open prs, push commits, and tell me they are ready to merge, but i always do the final merge myself. if you think a merge is needed, ask.

## scaling

- validate at small scale before scaling up
- run a sub-minute version first to verify the full pipeline works
- when scaling, only the scale parameter should change

## shared project instructions and skills

- follow the applicable `AGENTS.md` files loaded alongside `CLAUDE.md` for each project.
- use `plan` for implementation plans and `commit-message` for one-line conventional commit titles.
- use `code-reviewer`, `code-simplifier`, and `thermo-nuclear-code-quality-review` only when requested or when a targeted follow-up pass is clearly warranted.
- read each skill's `SKILL.md` before using it.
