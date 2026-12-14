---
description: Implement plan.md test-first, then verify with test-runner
argument-hint: [step numbers; default all unchecked]
---
Steps: $ARGUMENTS (default: all unchecked steps in plan.md)

1. Read plan.md. If it's missing, stop and tell me to run /plan.
2. If the plan touches ≤2 files, implement inline with the tdd-workflow skill. Otherwise delegate to the `implementer` agent.
3. Delegate verification to the `test-runner` agent. Save its summary verbatim to `.work/verify.md`.
4. On FAIL: fix (inline if small) and rerun test-runner. After 2 failed rounds, stop and report.
5. Report in ≤8 lines: steps done, files changed, test result. Then suggest /review.
