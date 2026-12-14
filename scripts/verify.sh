#!/usr/bin/env bash
# Harness Lite self-check: static limits, hook unit tests, bootstrap smoke test. Costs zero model tokens.
# Usage: scripts/verify.sh        Exit code = number of failures.
set -u
R="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
T="$R/template"; C="$T/.claude"
fails=0
ok()   { printf '  ok   %s\n' "$1"; }
bad()  { printf '  FAIL %s\n' "$1"; fails=$((fails+1)); }
check() { if eval "$2"; then ok "$1"; else bad "$1"; fi; }
fm()   { awk 'NR==1&&/^---$/{f=1;next} f&&/^---$/{exit} f' "$1"; }   # frontmatter of a .md file

echo "== static"
for j in "$C/settings.json" "$R/user-settings.json" "$R/stacks/node/package.json"; do
  check "valid JSON: ${j#$R/}" "jq -e . '$j' >/dev/null"
done
n_agents=$(ls "$C"/agents/*.md | wc -l); n_skills=$(ls -d "$C"/skills/*/ | wc -l)
n_cmds=$(ls "$C"/commands/*.md | wc -l); n_hooks=$(jq '[.hooks[][].hooks[]] | length' "$C/settings.json")
check "agents ≤6 ($n_agents)"   "[ $n_agents -le 6 ]"
check "skills ≤8 ($n_skills)"   "[ $n_skills -le 8 ]"
check "commands ≤6 ($n_cmds)"   "[ $n_cmds -le 6 ]"
check "hooks ≤4 ($n_hooks)"     "[ $n_hooks -le 4 ]"
check "no MCP servers" "[ ! -e '$T/.mcp.json' ] && ! jq -e '.mcpServers' '$C/settings.json' >/dev/null"
check "CLAUDE.md ≤100 lines ($(wc -l < "$T/CLAUDE.md"))" "[ $(wc -l < "$T/CLAUDE.md") -le 100 ]"
for f in "$C"/agents/*.md; do
  b=$(basename "$f" .md); h=$(fm "$f")
  check "agent $b: name/description/tools/model, ≤40 lines" \
    "grep -q '^name: $b\$' <<<\"\$h\" && grep -q '^description: ' <<<\"\$h\" && grep -q '^tools: ' <<<\"\$h\" && grep -q '^model: ' <<<\"\$h\" && [ $(wc -l < "$f") -le 40 ]"
done
for d in "$C"/skills/*/; do
  b=$(basename "$d"); f="$d/SKILL.md"; h=$(fm "$f")
  check "skill $b: name/description, ≤50 lines" \
    "grep -q '^name: $b\$' <<<\"\$h\" && grep -q '^description: .*Use .*Not for' <<<\"\$h\" && [ $(wc -l < "$f") -le 50 ]"
done
for f in "$C"/commands/*.md; do
  check "command /$(basename "$f" .md): description, ≤25 lines" "fm '$f' | grep -q '^description: ' && [ $(wc -l < "$f") -le 25 ]"
done
for f in "$C"/hooks/*.sh; do check "executable: ${f#$T/}" "[ -x '$f' ] && bash -n '$f'"; done
for f in "$R/bootstrap.sh" "$R/install-user-settings.sh"; do check "syntax: ${f#$R/}" "bash -n '$f'"; done
# every hook command in settings.json points at an existing script
while IFS= read -r cmd; do
  s="${cmd#\"\$CLAUDE_PROJECT_DIR\"/}"; s="${s%% *}"
  check "hook target exists: $s" "[ -x '$T/$s' ]"
done < <(jq -r '.hooks[][].hooks[].command' "$C/settings.json")

echo "== hooks"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
cp -R "$T/." "$TMP/p"; P="$TMP/p"; mkdir -p "$P/node_modules"
export CLAUDE_PROJECT_DIR="$P"
d=$(echo '{"source":"startup"}' | "$C/hooks/session-start.sh")
check "digest ≤2000 chars (${#d})" "[ ${#d} -le 2100 ]"
check "digest has Stack + Next steps" "grep -q '^## Stack' <<<\"\$d\" && grep -q '^## Next steps' <<<\"\$d\""
check "digest omits HTML comments" "! grep -q '<!--' <<<\"\$d\""
for i in $(seq 200); do echo '- [2026-01-01] x → y → z'; done >> "$P/.claude/memory/lessons.md"
check "digest warns when lessons.md >150 lines" "'$C/hooks/session-start.sh' </dev/null | grep -q 'over 150 lines'"
d=$(HL_DIGEST_MAX_CHARS=200 "$C/hooks/session-start.sh" </dev/null)
check "digest truncates at HL_DIGEST_MAX_CHARS" "grep -q 'truncated' <<<\"\$d\""

touch -d '1 hour ago' "$P/.claude/memory/handoff.md" 2>/dev/null || touch -t "$(date -v-1H +%Y%m%d%H%M)" "$P/.claude/memory/handoff.md"
echo x > "$P/src-change.js"
o=$(echo '{}' | "$C/hooks/memory-checkpoint.sh" precompact)
check "precompact: marker set after newer edit" "[ -f '$P/.claude/memory/.handoff-stale' ]"
check "precompact: systemMessage JSON" "jq -e .systemMessage <<<\"\$o\" >/dev/null"
check "next digest reports STALE" "'$C/hooks/session-start.sh' </dev/null | grep -q STALE"
touch -d '+1 minute' "$P/.claude/memory/handoff.md" 2>/dev/null || touch -t "$(date -v+1M +%Y%m%d%H%M)" "$P/.claude/memory/handoff.md"
"$C/hooks/session-start.sh" </dev/null >/dev/null
check "marker self-clears once handoff.md is newer" "[ ! -f '$P/.claude/memory/.handoff-stale' ]"
echo '{}' | "$C/hooks/memory-checkpoint.sh" end
check "end: no marker when handoff is fresh" "[ ! -f '$P/.claude/memory/.handoff-stale' ]"

guard() { jq -n --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' | (cd "$P" && "$C/hooks/bash-guard.sh") >/dev/null 2>&1; echo $?; }
for c in "cat package-lock.json" "cat node_modules/x/index.js" "less dist/app.min.js" "grep -rn foo ." \
         "find . -name '*.js'" "ls -R" "tree ." "cd x && cat yarn.lock" "cat ./dist/main.js"; do
  check "guard blocks: $c" "[ \$(guard \"$c\") = 2 ]"
done
for c in "npm test" "git diff --stat" "grep -rn foo src/" "grep -rn foo . --exclude-dir=node_modules" \
         "find . -path ./node_modules -prune -o -name '*.js' -print" "find src -name '*.js'" "cat src/build.js" \
         "ls -la" "cat src/build/x.js" "git ls-tree HEAD" "grep -n lodash package-lock.json | head"; do
  check "guard allows: $c" "[ \$(guard \"$c\") = 0 ]"
done
unset CLAUDE_PROJECT_DIR

echo "== bootstrap"
B="$TMP/demo app"
out=$("$R/bootstrap.sh" "$B" --name "Demo App" 2>&1)
check "bootstrap: smoke test passes" "grep -q 'smoke test: PASS' <<<\"\$out\""
check "bootstrap: no placeholders left" "! grep -rl '{{' '$B' --exclude-dir=.git >/dev/null"
check "bootstrap: slug in package.json" "jq -e '.name == \"demo-app\"' '$B/package.json' >/dev/null"
check "bootstrap: CI file in place" "[ -f '$B/.github/workflows/ci.yml' ]"
check "bootstrap: fresh project is not stale" "(cd '$B' && CLAUDE_PROJECT_DIR='$B' .claude/hooks/memory-checkpoint.sh end </dev/null) && [ ! -f '$B/.claude/memory/.handoff-stale' ]"
out=$("$R/bootstrap.sh" "$B" 2>&1)
check "bootstrap: rerun skips existing files" "grep -q 'skip (exists): CLAUDE.md' <<<\"\$out\""
N="$TMP/existing"; mkdir -p "$N"
"$R/bootstrap.sh" "$N" --no-scaffold --test "make test" >/dev/null 2>&1
check "bootstrap --no-scaffold: harness only" "[ -f '$N/CLAUDE.md' ] && [ ! -f '$N/package.json' ] && grep -q 'make test' '$N/CLAUDE.md'"

echo "== $fails failure(s)"
exit "$fails"
