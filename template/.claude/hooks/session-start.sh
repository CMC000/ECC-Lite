#!/usr/bin/env bash
# SessionStart hook: print a short memory digest (≤ HL_DIGEST_MAX_CHARS, default 2000 ≈ 500 tokens).
# Claude Code adds SessionStart stdout to the context. The full files stay in .claude/memory/.
set -u
MEM="${CLAUDE_PROJECT_DIR:-$(pwd)}/.claude/memory"
MAX="${HL_DIGEST_MAX_CHARS:-2000}"
[ -t 0 ] || cat >/dev/null   # drain hook JSON on stdin; not needed
[ -d "$MEM" ] || exit 0
# A handoff written after the marker means the marker is obsolete. Clearing it here means the model
# never needs to delete files in .claude/, which Claude Code protects.
[ -f "$MEM/.handoff-stale" ] && [ "$MEM/handoff.md" -nt "$MEM/.handoff-stale" ] && rm -f "$MEM/.handoff-stale"

# Print the body of "## <heading>" sections whose title matches $2, without blank or comment lines.
section() {
  [ -f "$1" ] || return 0
  awk -v h="$2" '
    /^## / { on = ($0 ~ ("^## (" h ")")); if (on) print; next }
    on && NF && $0 !~ /^[[:space:]]*<!--/ { print }' "$1"
}

digest="$(
  echo "# Memory digest (auto-loaded; full files in .claude/memory/)"
  if [ -f "$MEM/.handoff-stale" ]; then
    echo "! handoff.md is STALE ($(head -c 160 "$MEM/.handoff-stale")). Ask the user whether to run /handoff before new work."
  fi
  section "$MEM/project.md" "Purpose|Stack|Commands|Conventions"
  section "$MEM/handoff.md" "Current state|Next steps|Blockers"
  if [ -f "$MEM/lessons.md" ]; then
    n=$(grep -c '^- ' "$MEM/lessons.md" || true)
    echo "## Lessons: $n (grep .claude/memory/lessons.md by keyword before risky work)"
    if [ "$(wc -l < "$MEM/lessons.md")" -gt 150 ]; then
      echo "! lessons.md is over 150 lines: prune it with the handoff-writer skill."
    fi
  fi
)"

if [ "${#digest}" -gt "$MAX" ]; then
  printf '%s\n…(digest truncated at %s chars; read the files for more)\n' "${digest:0:$MAX}" "$MAX"
else
  printf '%s\n' "$digest"
fi
exit 0
