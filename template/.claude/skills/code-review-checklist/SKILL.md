---
name: code-review-checklist
description: Checklist for reviewing a diff for correctness, edge cases, tests, readability, and maintainability. Use in /review or from the reviewer agent. Not for security-specific review (use security-checklist).
---
# Code review checklist
Correctness
- Logic meets plan.md acceptance criteria.
- Off-by-one, null/undefined, empty input, unawaited async, error paths.
- No swallowed errors; failures surface with a clear message.
- No behavior change outside the plan's scope.
Tests
- Each acceptance criterion has a test, and the test would fail without the change.
- No flaky timing, network, or test-order dependence.
Readability
- Names say what, not how. Functions <50 lines, nesting ≤3, files <300 lines.
- No dead code, commented-out code, or debug logging.
Maintainability
- No duplication a small helper would remove, and no premature abstraction.
- Non-obvious public interfaces documented. README/CHANGELOG updated if behavior changed.
- New dependencies justified.
Severity
- Blocking: bug, data loss, broken or missing test for a criterion, security issue.
- Should fix: maintainability risk.
- Nit: style. Max 3.
