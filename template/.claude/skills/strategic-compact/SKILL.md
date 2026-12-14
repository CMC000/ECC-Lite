---
name: strategic-compact
description: Decides between /compact, /clear, or carrying on, and writes the /compact focus line. Use at phase boundaries (after research, plan approval, a green build, or review) or when context is getting long. Not for mid-implementation or mid-debugging.
---
# Strategic compact
| Situation | Action |
|---|---|
| Next task is unrelated to the current one | /handoff, then `/clear` |
| Phase done, same feature continues | /handoff, then `/compact <focus>` |
| Mid-implementation, debugging, or a multi-file refactor | keep going; don't compact |
| Context over ~60% and the phase isn't done | finish the current step, then compact |

Focus line: one line, ≤40 words, using this pattern:
`/compact Keep: goal and remaining steps from plan.md, files changed, open bugs, user preferences stated this session. Drop: file contents, logs, exploration detail.`

Why it can be short: plan.md, .work/*.md, and handoff.md already hold the state, and the
SessionStart hook reloads the memory digest after compaction.
The model can't run /compact or /clear itself. Print the line for the user to run.
