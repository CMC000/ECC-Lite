---
description: Show what this harness loads each session and remind me to check Claude Code's usage breakdown
allowed-tools: Bash(wc:*), Bash(grep:*), Bash(ls:*), Bash(.claude/hooks/session-start.sh)
---
Bytes loaded every session (≈ tokens = bytes ÷ 4):
- CLAUDE.md: !`wc -c < CLAUDE.md`
- Agent, skill, and command descriptions: !`grep -h '^description:' .claude/agents/*.md .claude/skills/*/SKILL.md .claude/commands/*.md | wc -c`
- SessionStart digest: !`.claude/hooks/session-start.sh < /dev/null | wc -c`
- Project MCP config: !`ls .mcp.json 2>/dev/null || echo "none"`
Memory file lengths (lines): !`wc -l .claude/memory/*.md`

Reply in ≤8 lines:
1. Total ≈tokens of the above that load each session.
2. Remind me to run `/context` (per-category breakdown: system, tools, MCP, memory files, skills, agents), `/usage` (5-hour and weekly limits), and `/cost` (this session).
3. Flag any file over 2k tokens, lessons.md over 150 lines, and any MCP server. Ask which skills or agents I haven't used lately, and propose one trim.
