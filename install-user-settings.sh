#!/usr/bin/env bash
# Merge user-settings.json into ~/.claude/settings.json. Shows a diff first and writes only if you answer "y".
# Usage: install-user-settings.sh [--dry-run]     Requires: jq
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}/settings.json"
command -v jq >/dev/null || { echo "jq is required (brew install jq / apt install jq)" >&2; exit 1; }

cur='{}'; [ -s "$DEST" ] && cur="$(cat "$DEST")"
printf '%s' "$cur" | jq -e . >/dev/null || { echo "$DEST is not valid JSON; fix it first." >&2; exit 1; }
new="$(jq -s '.[0] * .[1]' <(printf '%s' "$cur") "$HERE/user-settings.json")"

if diff -u --label "$DEST (current)" --label "$DEST (proposed)" \
     <(printf '%s' "$cur" | jq -S .) <(printf '%s' "$new" | jq -S .); then
  echo "Already up to date."; exit 0
fi
[ "${1:-}" = "--dry-run" ] && { echo "(dry run: nothing written)"; exit 0; }
read -r -p "Apply this change to $DEST? [y/N] " ok
[ "$ok" = "y" ] || [ "$ok" = "Y" ] || { echo "Not applied."; exit 0; }
mkdir -p "$(dirname "$DEST")"
[ -f "$DEST" ] && cp "$DEST" "$DEST.bak.$(date +%Y%m%d%H%M%S)" && echo "Backup: $DEST.bak.*"
printf '%s\n' "$new" | jq . > "$DEST"
echo "Applied. Restart Claude Code to pick it up."
