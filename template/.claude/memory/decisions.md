# Decisions (ADR log)
<!-- Append-only, newest last. Each entry: "## ADR-NNN: title (YYYY-MM-DD)" + Context / Decision / Consequences, ≤6 lines. -->

## ADR-001: Adopt the Harness Lite workflow ({{DATE}})
- Context: projects need a fast, low-token start on a Claude Pro plan.
- Decision: plan → TDD build → verify → review → handoff, with file hand-offs and file-based memory.
- Consequences: phase files live in plan.md and .work/; memory lives in .claude/memory/.
