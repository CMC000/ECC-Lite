---
name: tdd-workflow
description: Red-green-refactor loop for adding a feature or fixing a bug with tests written first. Use when implementing a plan.md step or fixing a bug. Not for docs-only or config-only changes.
---
# TDD workflow
1. RED: write one small failing test that states the behavior. Name it after the behavior, not the function.
   Run only that test. It must fail for the expected reason, not a syntax or import error.
2. GREEN: write the minimum code to pass. No extra features.
3. REFACTOR: remove duplication and improve names. Tests stay green.
4. Repeat for each behavior. Run the full suite at the end of the step.

Bug fix: first write a test that reproduces the bug, then fix it.

Rules
- One behavior per test, in arrange / act / assert order.
- Test public behavior, not internals. Mock only at I/O boundaries.
- Edge cases worth a test: empty input, boundaries, invalid input, error paths.
- Coverage target: see project.md. The default is a test for every acceptance criterion.
- Node: `node --test` (built-in runner) with `node:assert/strict`. Run one file: `node --test tests/x.test.js`.
- Keep output short: `npm test 2>&1 | tail -n 30`.
