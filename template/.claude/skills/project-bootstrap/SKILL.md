---
name: project-bootstrap
description: First-session setup after bootstrap.sh copied Harness Lite into a project. Fills project.md (purpose, stack, commands, conventions) and seeds handoff.md. Use when project.md still has TODO markers or the user says "set up this project". Not for ongoing work.
---
# Project bootstrap
1. Infer cheaply: read the `scripts` block of package.json (or the build file) and run `git ls-files | head -50`.
   Never read lockfiles or node_modules.
2. Ask the user, in one message of at most 5 questions, for what you can't infer:
   purpose and users, stack choices, deploy target, coverage target, hard constraints.
3. Fill .claude/memory/project.md: Purpose, Stack, Commands, Conventions, Constraints.
   ≤40 lines, bullets only. The digest loads Purpose, Stack, Commands, and Conventions every session, so keep them tight.
4. If the test, build, or lint commands differ, update the Commands table in CLAUDE.md.
5. Append an ADR to decisions.md for each stack choice the user made.
6. Rewrite handoff.md: Current state "bootstrapped"; Next steps = the first feature to /plan.
   Batch the memory writes: each write in .claude/ asks the user for approval.
