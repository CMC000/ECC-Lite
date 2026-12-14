---
name: release-checklist
description: Steps to cut a release, from tests and a security pass through version bump, changelog, and tag. Use when the user says release, ship, publish, or tag a version. Not for everyday commits.
---
# Release checklist
1. Clean tree: `git status --short` is empty, and the branch is main and up to date.
2. Verify: delegate the full test and build run to test-runner. It must PASS.
3. Security: run security-reviewer on `git diff <last-tag>..HEAD`. `npm audit --omit=dev` shows no high or critical issues.
4. Version (semver: breaking → major, feature → minor, fix → patch): `npm version <x> --no-git-tag-version`.
5. CHANGELOG.md: add `## [x.y.z] - YYYY-MM-DD` with Added / Changed / Fixed, built from `git log --oneline <last-tag>..HEAD`.
6. Check that README usage matches the actual CLI or API.
7. Commit `chore: release vX.Y.Z` and tag `vX.Y.Z`. Ask the user before pushing or publishing.
8. Update handoff.md. Add an ADR only if something non-routine happened.
