# Harness Lite

A small, token-efficient Claude Code setup for a Claude Pro plan. Copy it into a new project, and every project starts with
the same agents, delegation rules, file-based memory, and token discipline.

Inspired by [affaan-m/ECC](https://github.com/affaan-m/ECC). It keeps ECC's settings baseline, skills-on-demand, and strategic compaction, at about 1/20th of the surface.

## New project in under 2 minutes
```bash
# one-time, per machine
git clone <this-repo> ~/harness-lite
~/harness-lite/install-user-settings.sh        # shows a diff of ~/.claude/settings.json; writes only on "y"

# per project
~/harness-lite/bootstrap.sh ~/code/my-app      # Node scaffold + harness + git init + smoke test
cd ~/code/my-app && claude
> use the project-bootstrap skill              # fills .claude/memory/project.md (asks ≤5 questions)
> /plan <first feature>
```
For an existing project or a non-Node stack, add the harness only:
`bootstrap.sh . --no-scaffold --test "make test" --build "make"`. Existing files are skipped unless you pass `--force`.

## What you get
| Piece | Count | Where |
|---|---|---|
| Agents: explorer, planner, implementer, reviewer, security-reviewer, test-runner | 6 | `template/.claude/agents/` |
| Skills: tdd-workflow, project-bootstrap, code-review-checklist, security-checklist, handoff-writer, strategic-compact, api-design, release-checklist | 8 | `template/.claude/skills/` |
| Commands: /plan /build /review /handoff /compact-now /usage-check | 6 | `template/.claude/commands/` |
| Hooks: SessionStart digest, PreCompact + SessionEnd stale check, Bash bloat guard | 4 | `template/.claude/hooks/`, `settings.json` |
| Memory: project, decisions (ADR), lessons, handoff | 4 files | `template/.claude/memory/` |
| MCP servers | 0 | add only with intent; each one costs context on every turn |

Workflow: `template/docs/WORKFLOW.md`. Settings, thinking vs effort, and measured costs: `template/docs/TOKEN-BUDGET.md`.

## Gotchas (found in the dry run)
- **Trust the workspace once.** Until you run `claude` interactively in a new project and accept the trust dialog,
  Claude Code ignores `permissions.allow` from `.claude/settings.json`, so you'll see extra prompts.
- **Memory writes always prompt.** Claude Code protects `.claude/`, and no allow rule unlocks writes there.
  `/handoff` and the instinct step therefore ask you to approve each memory file. Writes are batched to keep this to 1–2 clicks.
  It's also a safety feature: memory is auto-injected into every session, so you see every change to it.
- **Command names.** `/plan` and `/review` resolve to these project commands (verified on Claude Code 2.1.346).
  If a future built-in shadows one, rename the file, e.g. `hl-review.md`.

## User-level settings (`user-settings.json`)
```json
{ "model": "sonnet",
  "env": { "CLAUDE_CODE_EFFORT_LEVEL": "medium", "CLAUDE_CODE_SUBAGENT_MODEL": "haiku", "MAX_THINKING_TOKENS": "10000" } }
```
Opus only when you ask (`/model opus`). `MAX_THINKING_TOKENS` binds only fixed-budget thinking; on adaptive models, effort is the cap.
See TOKEN-BUDGET.md.

## Maintaining the template
- `scripts/verify.sh` checks JSON, frontmatter, size caps, component counts, hook behaviour, and bootstrap. It costs zero tokens; run it after every edit.
- Caps: CLAUDE.md ≤100 lines, SKILL.md ≤50, agent ≤40, command ≤25, digest ≤2000 chars, ≤6 agents, ≤8 skills, ≤6 commands, ≤4 hooks.
