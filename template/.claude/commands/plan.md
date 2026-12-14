---
description: Research if needed, write plan.md for a change, then stop for approval
argument-hint: <what to build or fix>
---
Request: $ARGUMENTS

1. If answering needs reading more than ~5 files, delegate to the `explorer` agent and save its summary verbatim to `.work/research.md`. Otherwise skip this step.
2. Delegate to the `planner` agent with the request (and the `.work/research.md` path if it exists). It writes `plan.md`.
3. Show me the planner's summary and open questions, then stop. Don't implement until I approve.
