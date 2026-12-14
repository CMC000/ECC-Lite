---
name: security-checklist
description: Security checklist for diffs and new code covering secrets, injection, auth, input validation, and dependencies. Use in /review when changes touch input, auth, shell, file paths, network, or package manifests, and before a release. Not for general style review.
---
# Security checklist
Secrets
- No keys, tokens, or passwords in code, tests, fixtures, or logs.
  Grep: `(api[_-]?key|secret|token|passw(or)?d|BEGIN [A-Z ]*PRIVATE KEY)`
- .env files are gitignored. Config comes from env and is validated at startup.
Injection
- Shell: never build command strings from input. Use argv arrays (`execFile`, `spawn` without `shell: true`).
- SQL/NoSQL: parameterized queries only.
- Paths: resolve, then confirm the result is under an allowed root (no `../` traversal).
- HTML: escape output. No `innerHTML` with user data.
- No `eval`, `new Function`, or unsafe deserialization of untrusted input.
Auth
- Every new endpoint or command checks authn and authz. Deny by default.
- Errors don't leak stack traces, secrets, or whether a user exists.
Input
- Validate type, length, and range at boundaries. Fail fast with clear errors.
Dependencies
- New deps are maintained, widely used, minimal, and pinned via the lockfile.
- `npm audit --omit=dev` shows no high or critical issues. Watch for install scripts from unknown packages.
Severity: CRITICAL (exploitable now) > HIGH > MEDIUM > LOW.
