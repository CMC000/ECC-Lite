# {{PROJECT_NAME}} — Claude guide

This is a lookup table, not a manual. Open a linked file only when its row applies.

## Where things are
| Need | Read |
|---|---|
| Stack, commands, conventions | `.claude/memory/project.md` |
| Current state, next step | `.claude/memory/handoff.md` (digest auto-loads at session start) |
| Why something is the way it is | `.claude/memory/decisions.md` |
| Known pitfalls | `.claude/memory/lessons.md` (grep by keyword, don't read whole) |
| Phase workflow, file hand-offs | `docs/WORKFLOW.md` |
| Token settings, measured costs | `docs/TOKEN-BUDGET.md` |
| Active plan | `plan.md` |
| Phase outputs | `.work/research.md`, `.work/verify.md`, `.work/review.md` |

## Commands
| Task | Command |
|---|---|
| Test | `{{TEST_CMD}}` |
| Build | `{{BUILD_CMD}}` |
| Lint | `{{LINT_CMD}}` |

## Models
- Main thread: Sonnet, effort medium. Opus only when the user asks for it.
- Subagents: Haiku by default. An agent file's `model:` overrides.

## Delegation
Delegate only when BOTH are true:
1. the task reads more than ~5 files, OR produces more than ~2k tokens of output the main thread doesn't need, AND
2. the result can come back as a summary.

| Don't delegate | Always delegate |
|---|---|
| single-file edit or quick question | repo exploration → `explorer` |
| task needs back-and-forth with the user | test/build runs → `test-runner` |
| main-thread context is essential and would need re-sending | review of large diffs (>300 lines) → `reviewer` |

- Never run more than 2 subagents in parallel.
- Every agent returns a summary of ≤200 words, never raw content.
- When a command says "save verbatim to .work/X.md", write the agent's summary as-is.

## Workflow (details: docs/WORKFLOW.md)
`/plan` → plan.md → `/build` (TDD) → .work/verify.md → `/review` → .work/review.md → `/handoff`
- `/clear` between unrelated tasks.
- `/compact` only at phase boundaries (use `/compact-now`), never mid-task.

## Memory rules
- Store distilled facts and decisions. Never store transcripts, logs, or code dumps.
- decisions.md: append dated ADR entries only; never rewrite old ones.
- lessons.md: one line per lesson. When it passes 150 lines, prune it with the handoff-writer skill.
- Instinct: if the user corrects you on the same thing twice, propose ONE line for lessons.md
  (`- [YYYY-MM-DD] mistake → fix → rule`). Append it only after the user approves.
- If the digest says handoff is STALE, ask whether to run `/handoff` before starting new work.
- Claude Code asks the user to approve every write in .claude/, so batch memory updates into one `/handoff`.

## Token discipline
- Never read lockfiles, build output, or node_modules. Settings deny Read; the bash-guard hook blocks Bash dumps.
- Use Grep/Glob before Read. For files over 300 lines, read line ranges.
- Trim noisy output: `<cmd> 2>&1 | tail -n 30`. Otherwise let test-runner summarize.
- Don't re-read a file that is already in context.
- No MCP servers without the user's approval.
