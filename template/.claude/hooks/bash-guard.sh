#!/usr/bin/env bash
# PreToolUse(Bash) hook: block commands that would dump dependency, lockfile, or build output into context.
# Exit 2 blocks the call, and stderr is shown to Claude so it can retry a cheaper way.
# Read deny rules in settings.json don't cover Bash, which is why this hook exists.
set -u
in="$(cat)"
if command -v jq >/dev/null 2>&1; then
  cmd="$(printf '%s' "$in" | jq -r '.tool_input.command // empty' 2>/dev/null)"
else
  cmd="$(printf '%s' "$in" | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\(\([^"\\]\|\\.\)*\)".*/\1/p')"
fi
[ -n "$cmd" ] || exit 0
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
has() { printf '%s' "$cmd" | grep -Eq -- "$1"; }
block() { echo "bash-guard: $1" >&2; exit 2; }

S='(^|[;&|(`[:space:]])'                       # start of a command word
END='($|[^A-Za-z0-9_.-])'
LOCK="(package-lock\.json|yarn\.lock|pnpm-lock\.yaml|poetry\.lock|uv\.lock|Cargo\.lock|\.min\.js|\.js\.map|\.css\.map)$END"
GEN="(node_modules|dist|build|out|coverage|\.next|\.venv)/"   # dependency/build dirs at the project root
ROOTARG='[[:space:]]\./?([[:space:]]|$|[;&|)])'  # targets "." or "./"

# 1. Dumping a whole lockfile, generated file, or dependency/build file.
DUMP="${S}(cat|less|more|bat|nl)[[:space:]]"
if has "$DUMP[^;&|]*$LOCK" || has "$DUMP([^;&|]*[[:space:]\"'=])?(\./)?$GEN"; then
  block "dumping lockfiles/generated/dependency files wastes tokens. Use: grep -n '<pattern>' <file> | head -n 20"
fi

if [ -d "$ROOT/node_modules" ] || [ -d "$ROOT/.venv" ]; then
  # 2. Recursive grep over the project root without excluding dependency dirs.
  if has "${S}e?grep[[:space:]]+(-[A-Za-z]*[rR]|--recursive)" && has "$ROOTARG" && ! has '--exclude-dir'; then
    block "recursive grep of . scans node_modules. Use the Grep tool (respects .gitignore) or add --exclude-dir=node_modules."
  fi
  # 3. Listing the whole tree.
  if has "${S}find[[:space:]]+\.?/?([[:space:]]|$)" && ! has '(-prune|-not -path|! -path|node_modules|-maxdepth)'; then
    block "find . without excluding node_modules lists thousands of files. Use the Glob tool or git ls-files."
  fi
  if has "${S}(ls[[:space:]]+-[A-Za-z]*R[A-Za-z]*|tree)[[:space:]]*(\./?)?[[:space:]]*($|[;&|)])"; then
    block "recursive listing includes node_modules. Use git ls-files, the Glob tool, or tree -I node_modules -L 2."
  fi
fi
exit 0
