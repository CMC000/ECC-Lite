#!/usr/bin/env bash
# PreCompact / SessionEnd hook. Usage: memory-checkpoint.sh precompact|end
# If any project file changed after handoff.md was last written, it drops a .handoff-stale marker.
# SessionEnd can't talk to the model, so the next SessionStart digest reports the marker.
# PreCompact also shows the user a reminder (systemMessage).
set -u
MODE="${1:-end}"
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
MEM="$ROOT/.claude/memory"
H="$MEM/handoff.md"
[ -t 0 ] || cat >/dev/null
[ -d "$MEM" ] || exit 0

[ -f "$MEM/.handoff-stale" ] && [ "$H" -nt "$MEM/.handoff-stale" ] && rm -f "$MEM/.handoff-stale"
newer=""
if [ -f "$H" ]; then
  newer=$(cd "$ROOT" && find . -type f -newer "$H" \
    -not -path './.git/*' -not -path './node_modules/*' -not -path './.work/*' \
    -not -path './.claude/memory/*' -not -path './dist/*' -not -path './build/*' \
    -not -path './coverage/*' 2>/dev/null | head -n 1)
fi

if [ ! -f "$H" ] || [ -n "$newer" ]; then
  printf '%s at %s; %s changed after the last handoff\n' "$MODE" "$(date -u +%Y-%m-%dT%H:%MZ)" "${newer#./}" > "$MEM/.handoff-stale"
  if [ "$MODE" = precompact ]; then
    printf '{"systemMessage":"Harness Lite: handoff.md is older than your latest changes. Run /handoff after compaction (or use /compact-now next time)."}\n'
  fi
fi
exit 0
