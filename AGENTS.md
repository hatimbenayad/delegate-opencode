# AGENTS.md

This repository provides the **`delegate`** Agent Skill — a reusable manager-and-reviewer workflow for delegating coding tasks to [OpenCode](https://opencode.ai) from the terminal.

## Supported Agent Runtimes

| Agent / Tool | Discovery Path | Invocation |
| :--- | :--- | :--- |
| **Google Antigravity** | `.agents/skills/delegate/SKILL.md` | `/delegate <task>` |
| **Claude Code** | `.claude/skills/delegate/SKILL.md` & `.claude/commands/delegate.md` | `/delegate <task>` |
| **OpenAI Codex** | `.agents/skills/delegate/SKILL.md` & `AGENTS.md` | `$delegate <task>` or ask to use the `delegate` skill |

## Repository Rules for Agents

1. **Single Source of Truth**: Keep `.agents/skills/delegate/SKILL.md` and `.claude/skills/delegate/SKILL.md` in sync whenever updating the workflow.
2. **No Invented Flags or Models**: Never hardcode unverified OpenCode CLI flags or model IDs. Always instruct the agent to verify them via `opencode --help`, `opencode run --help`, and `opencode models`.
3. **Non-Interactive Shell Safety**: Always keep stdin closed when invoking `opencode run` in automated/non-interactive terminals (pipe the prompt or `< /dev/null`) to prevent hangs.
4. **Gitflow Hygiene**:
   - Production releases live on `main`.
   - Active integration happens on `develop`.
   - New work branches off `develop` (`feat/*`, `fix/*`, `docs/*`) or `main` (`hotfix/*`).
   - Never force-push or push directly to `main`.
