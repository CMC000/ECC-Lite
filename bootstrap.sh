#!/usr/bin/env bash
# Harness Lite bootstrap: copy the template into a new or existing project and fill in its details.
# Usage: bootstrap.sh <target-dir> [--name NAME] [--no-scaffold] [--test CMD] [--build CMD] [--lint CMD] [--force]
#   --no-scaffold  copy only the harness (.claude/, CLAUDE.md, docs/, .gitignore); no Node files
#   --force        overwrite files that already exist (default: skip them and say so)
set -euo pipefail
shopt -u patsub_replacement 2>/dev/null || true   # bash 5.2+: keep "&" literal in ${var//x/y}
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
usage() { sed -n '3,5p' "$0" | sed 's/^# \{0,1\}//'; exit "${1:-0}"; }

[ $# -ge 1 ] || usage 2
case "$1" in -h|--help) usage 0;; esac
TARGET="$1"; shift
NAME=""; SCAFFOLD=1; FORCE=0; TEST_CMD=""; BUILD_CMD=""; LINT_CMD=""
while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME="$2"; shift 2;;
    --no-scaffold) SCAFFOLD=0; shift;;
    --test) TEST_CMD="$2"; shift 2;;
    --build) BUILD_CMD="$2"; shift 2;;
    --lint) LINT_CMD="$2"; shift 2;;
    --force) FORCE=1; shift;;
    -h|--help) usage 0;;
    *) echo "unknown option: $1" >&2; usage 2;;
  esac
done

mkdir -p "$TARGET"
TARGET="$(cd "$TARGET" && pwd)"
[ -n "$NAME" ] || NAME="$(basename "$TARGET")"
SLUG="$(printf '%s' "$NAME" | tr '[:upper:] ' '[:lower:]-' | tr -cd 'a-z0-9._-')"
DATE="$(date +%Y-%m-%d)"

if [ "$SCAFFOLD" = 1 ] || [ -f "$TARGET/package.json" ]; then
  STACK="Node.js 22 (ESM), node:test, zero runtime dependencies"
  [ "$SCAFFOLD" = 1 ] || STACK="Node.js (existing project; confirm with the project-bootstrap skill)"
  : "${TEST_CMD:=npm test}" "${BUILD_CMD:=npm run build}" "${LINT_CMD:=none (add eslint when needed)}"
else
  STACK="TODO: describe the stack (project-bootstrap skill)"
  : "${TEST_CMD:=TODO}" "${BUILD_CMD:=TODO}" "${LINT_CMD:=TODO}"
fi

COPIED=()
copy_tree() { # <src-dir>: copy every file into $TARGET, skipping existing ones unless --force
  local src="$1" f dst
  while IFS= read -r f; do
    f="${f#./}"; dst="$TARGET/$f"
    if [ -e "$dst" ] && [ "$FORCE" = 0 ]; then echo "  skip (exists): $f"; continue; fi
    mkdir -p "$(dirname "$dst")"; cp "$src/$f" "$dst"; COPIED+=("$dst")
  done < <(cd "$src" && find . -type f | sort)
}

fill() { # replace {{PLACEHOLDERS}} in one file
  local f="$1" c
  grep -q '{{' "$f" 2>/dev/null || return 0
  c="$(cat "$f"; printf x)"; c="${c%x}"
  c="${c//'{{PROJECT_NAME}}'/"$NAME"}";  c="${c//'{{PROJECT_SLUG}}'/"$SLUG"}"
  c="${c//'{{STACK}}'/"$STACK"}";        c="${c//'{{DATE}}'/"$DATE"}"
  c="${c//'{{TEST_CMD}}'/"$TEST_CMD"}";  c="${c//'{{BUILD_CMD}}'/"$BUILD_CMD"}"
  c="${c//'{{LINT_CMD}}'/"$LINT_CMD"}"
  printf '%s' "$c" > "$f"
}

echo "Harness Lite → $TARGET"
copy_tree "$HERE/template"
[ "$SCAFFOLD" = 1 ] && copy_tree "$HERE/stacks/node"
for f in "${COPIED[@]}"; do fill "$f"; done
chmod +x "$TARGET"/.claude/hooks/*.sh
[ -f "$TARGET/src/cli.js" ] && chmod +x "$TARGET/src/cli.js"

if [ ! -d "$TARGET/.git" ] && command -v git >/dev/null; then
  git -C "$TARGET" init -q
  if git -C "$TARGET" config user.email >/dev/null; then
    git -C "$TARGET" add -A && git -C "$TARGET" commit -qm "chore: bootstrap from Harness Lite" && echo "  git: initial commit created"
  else
    echo "  git: repo initialised; set user.name/user.email to commit"
  fi
fi

if [ "$SCAFFOLD" = 1 ] && command -v npm >/dev/null; then
  (cd "$TARGET" && npm test --silent >/dev/null 2>&1) && echo "  smoke test: PASS" || echo "  smoke test: FAIL (run npm test)"
fi
touch "$TARGET/.claude/memory/handoff.md"   # baseline for stale detection: nothing has changed since the handoff

cat <<EOF
Done ($((${#COPIED[@]})) files). Next:
  cd "$TARGET" && claude
  > use the project-bootstrap skill      # fills project.md (one-time)
  > /plan <first feature>
EOF
