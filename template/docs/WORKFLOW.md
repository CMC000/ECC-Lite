# Workflow

research → plan → implement → verify → review → handoff

Each phase writes a file that the next phase reads. That lets you `/clear` or `/compact` between phases without losing state.

| Phase | Who | Reads | Writes | Command |
|---|---|---|---|---|
| Research | `explorer` (haiku), only if more than ~5 files matter | repo | `.work/research.md` | `/plan` |
| Plan | `planner` (sonnet) | request, research.md, project.md, lessons.md | `plan.md` | `/plan` |
| Implement | main thread (≤2 files) or `implementer` (sonnet), test-first | plan.md | code, tests, ticks in plan.md | `/build` |
| Verify | `test-runner` (haiku) | test/build output | `.work/verify.md` | `/build` |
| Review | main thread (≤300 lines) or `reviewer` (sonnet), plus `security-reviewer` (haiku) for risky changes | git diff, plan.md | `.work/review.md` | `/review` |
| Handoff | `handoff-writer` skill | git status, plan.md, .work/ | `.claude/memory/handoff.md` (+ ADRs, lessons) | `/handoff` |

## A typical session
1. `claude`. The SessionStart hook loads the memory digest: stack, current state, next steps.
2. `/plan add X`. Read plan.md, edit it directly if needed, then say "approved".
3. Optionally `/compact-now`, if research was long.
4. `/build`, then `/review`. Fix blocking items and rerun `/review`.
5. `/handoff`, commit, then `/clear` before the next unrelated task.

## Context hygiene
- `/clear` between unrelated tasks, after `/handoff`.
- `/compact` only at phase boundaries: after plan approval, after a green build, after review.
  `/compact-now` checkpoints memory and prints the focus line for you.
- Never compact mid-implementation, mid-debugging, or mid-refactor.
- After `/clear` or `/compact`, the SessionStart hook reloads the digest (≤2000 chars ≈ 500 tokens).

## Memory (`.claude/memory/`)
| File | Holds | Updated by |
|---|---|---|
| project.md | purpose, stack, commands, conventions, constraints | project-bootstrap skill; you |
| decisions.md | dated ADRs, append-only | handoff-writer, planner (flags decisions that need one) |
| lessons.md | one-line `mistake → fix → rule` entries | only with your approval |
| handoff.md | current state, next steps, blockers | `/handoff` |

- Instinct: when you correct Claude twice on the same thing, it proposes a one-line rule for lessons.md, and you approve or reject it.
- Stale detection: at SessionEnd and PreCompact, a hook checks for files changed after handoff.md and drops a `.handoff-stale` marker.
  The next digest flags it, and Claude asks whether to run `/handoff`.

## Hooks (`.claude/hooks/`, configured in `.claude/settings.json`)
| Event | Script | Effect |
|---|---|---|
| SessionStart (startup, clear, compact) | session-start.sh | prints the memory digest into context |
| PreCompact | memory-checkpoint.sh precompact | sets the stale marker and shows you a reminder |
| SessionEnd | memory-checkpoint.sh end | sets the stale marker for the next session |
| PreToolUse (Bash) | bash-guard.sh | blocks `cat` of lockfiles, root-level `grep -r`/`find`/`ls -R` into node_modules |

## When things go wrong
- Tests fail twice in `/build`: stop and re-plan the step instead of thrashing.
- Review finds a blocking issue: fix it, then rerun `/review` (inline review of a small diff is cheap).
- Digest says STALE: run `/handoff` before new work.
- A subagent returns a raw dump instead of a summary: tighten that agent's Output section.
