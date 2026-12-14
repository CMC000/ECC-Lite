# Token budget (Claude Pro)

## Settings
User level (`~/.claude/settings.json`, installed by `install-user-settings.sh`):

| Setting | Value | Why |
|---|---|---|
| `model` | `sonnet` | Handles most coding work. Switch with `/model opus` only for hard reasoning, and only when you ask. |
| `CLAUDE_CODE_EFFORT_LEVEL` | `medium` | Caps adaptive reasoning on models that support effort. Raise it for one session with `claude --effort high`, not globally. |
| `CLAUDE_CODE_SUBAGENT_MODEL` | `haiku` | Default for subagents. An agent file's `model:` overrides it (planner, implementer, and reviewer use sonnet). |
| `MAX_THINKING_TOKENS` | `10000` | Caps fixed-budget thinking only (see below). |

Project level (`.claude/settings.json`): Read deny rules for dependency, build, lockfile, and secret files, plus 4 hooks. No MCP servers.

## Thinking: MAX_THINKING_TOKENS vs adaptive thinking
- **Fixed-budget models** (older ones, or any model with `CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1`):
  `MAX_THINKING_TOKENS` is a hard ceiling on thinking tokens per request. 10000 keeps long chains in check.
- **Adaptive-thinking models** (Sonnet/Opus 4.6 and later, including the 5.x family): the model decides how much to think,
  and a positive `MAX_THINKING_TOKENS` is **ignored**. The lever there is **effort**. `medium` is the practical cap.
- Don't set `CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING=1` just to make the budget bind.
  Adaptive at medium effort usually spends less than a fixed 10k budget on simple turns, and more only when it's needed.
- Keeping `MAX_THINKING_TOKENS` is harmless. It protects fixed-budget models (for example, an older Haiku as subagent).
- Measured in the dry run: Sonnet at medium effort spent ~1.8k thinking tokens over the whole build phase, and Haiku ~2k
  over the whole review. Effort, not the 10k cap, is what kept it low.
- Check what applies on your build: `claude --debug` shows the request's thinking config. Ctrl+O shows thinking output.

## Fixed per-session cost of this harness
Measure it in your project with `/usage-check`, and use `/context` for the authoritative breakdown.
Measured on a freshly bootstrapped project (Claude Code 2.1.346):

| Item | Size | ≈ Tokens | Paid |
|---|---|---|---|
| Claude Code's own system prompt + tools | n/a | ~20,500 | every turn (cached; a 1-turn Haiku "ok" read 20.5k from cache) |
| CLAUDE.md | 2.9 KB | ~730 | every turn |
| Agent + skill + command descriptions (20 lines) | 3.8 KB | ~940 | every turn |
| SessionStart digest | 1.0 KB (cap 2.0 KB) | ~250 (cap 500) | every turn after startup, /clear, /compact |
| **Harness total** | | **~1.9k** | ≈ 9% on top of the Claude Code floor |

Skill bodies (13–24 lines each) load only when used. Hooks cost nothing in context except the digest.

## Measured cost per phase (toy task: wc-lite CLI)
Each phase ran as a separate headless session (same as `/clear` between phases), with main = Sonnet, effort medium, and subagent default = Haiku.
cw = cache write, cr = cache read, out = output. Cache reads are ~10× cheaper than fresh input.
"Share" is each phase's slice of the workflow's API-list-price total (~$0.81). On Pro that price isn't billed; it's a proxy for how much of your limits a phase eats.

| Phase | Agents used | Sonnet cw / cr / out | Haiku cw / cr / out | Share |
|---|---|---|---|---|
| Research | explorer | 10.9k / 74k / 1.8k | 10.6k / 21k / 1.6k | 9% |
| Plan | planner | 22.6k / 78k / 5.8k | n/a | 17% |
| Build + verify | implementer, test-runner | 40.9k / 548k / 17.1k | 5.7k / 8k / 0.6k | **43%** |
| Review (377-line diff) | reviewer, security-reviewer | 25.0k / 177k / 4.1k | 14.4k / 34k / 3.5k | 18% |
| Handoff (*) | n/a | 11.5k / 101k / 1.6k | n/a | 9% |
| Fresh session (digest check) | n/a | 6.3k / 13k / 0.2k | n/a | 4% |

(*) 7 turns, because the memory writes were denied in headless mode. With the writes approved and the one-call gather, expect ~3 turns (about half).

What cost more than expected, and the trims already applied:
1. **Build: 43%.** The planner over-scoped a toy CLI (7 steps, 5 modules, 49 tests). Every implementer turn re-reads the growing context.
   Trims: the planner caps at 2–6 steps, ≤2 new source files for small features, plan.md ≤40 lines.
   The implementer runs one test per RED/GREEN, not whole suites.
2. **Plan output (5.8k tokens)** came from a 60-line plan plus a long summary. The cap is now 40 lines.
3. **Review** went to the Sonnet reviewer because the diff passed 300 lines. That's correct, but a smaller plan keeps more reviews inline.
4. **Handoff retries** (see *). Fixed by gathering in one Bash call and writing each file once.
5. **Research** used explorer on a 10-file repo only to exercise it. `/plan` skips explorer when ≤5 files matter.

Further trims if you hit limits (not applied):
- Set the reviewer to `model: haiku` for diffs under ~500 lines, keeping Sonnet for large or risky ones.
- Skip security-reviewer for changes that only touch tests or docs.
- Implement inline (no implementer subagent) when the plan has ≤3 steps. That saves the subagent's ~10k-token startup.

## Habits that matter more than settings
1. `/clear` between unrelated tasks. Stale context is re-sent on every turn.
2. `/compact` at phase boundaries only (`/compact-now`).
3. Delegate exploration and test runs. A subagent can read 20 files and return 200 words.
4. Never let raw logs into the main thread. test-runner returns failures only.
5. Keep CLAUDE.md, the digest, and descriptions small. They are paid on every turn of every session.
6. Every MCP server adds tool definitions to every turn. Prefer CLIs (`gh`, `git`).
7. Check `/usage` before starting a big task near the end of a 5-hour window.
