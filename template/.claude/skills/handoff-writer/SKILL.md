---
name: handoff-writer
description: Updates .claude/memory/handoff.md with distilled current state and next steps, plus decisions.md and lessons.md when needed. Use at session end, before /compact, when the memory digest says handoff is STALE, or via /handoff. Not for mid-task notes.
---
# Handoff writer
1. Gather in ONE Bash call: `git status --short; git log --oneline -5; grep -E '^- \[( |x)\]' plan.md; head -n 3 .work/*.md`
   Don't re-read code. Write each memory file in a single Write (Claude Code asks the user to approve writes in .claude/).
2. Overwrite .claude/memory/handoff.md (≤40 lines) with exactly these sections:
   `## Current state`: 3–6 bullets on what works and what's half-done (file:line)
   `## Next steps`: an ordered list; each step fits in one session
   `## Blockers`: or "none"
   `## Updated`: YYYY-MM-DD
3. decisions.md: append a dated ADR only when a decision changed direction.
   Format: `## ADR-NNN: title (date)` + Context / Decision / Consequences, ≤6 lines. Never edit old entries.
4. lessons.md: append only user-approved one-liners: `- [YYYY-MM-DD] mistake → fix → rule`.
   If lessons.md is over 150 lines: merge duplicates, drop lessons now enforced by tests or lint,
   get it to ≤100 lines, and tell the user what was removed.
5. Don't delete the `.handoff-stale` marker; the hooks clear it once handoff.md is newer.
6. Reply in ≤5 lines with what changed in memory.
Never paste transcripts, logs, or code blocks into memory files.
