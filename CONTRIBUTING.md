# Contributing to `delegate-opencode`

We use **Gitflow** so `main` always stays stable and ready for direct installation.

## Branching Model (Gitflow)

| Branch | Purpose | Branches From | Merges Into |
| :--- | :--- | :--- | :--- |
| `main` | Production-ready releases (tagged `vX.Y.Z`) | — | — |
| `develop` | Integration branch for upcoming changes | `main` | `main` (via release PR) |
| `feat/<slug>` | New features or agent integrations | `develop` | `develop` |
| `fix/<slug>` | Bug fixes for upcoming release | `develop` | `develop` |
| `release/vX.Y.Z` | Release prep, changelog, version bumps | `develop` | `main` & `develop` |
| `hotfix/<slug>` | Urgent production fixes | `main` | `main` & `develop` |

## Standard Workflow

1. Branch off the latest `develop`:
   ```bash
   git checkout develop
   git pull --ff-only origin develop
   git checkout -b feat/my-improvement
   ```
2. Keep the skill definitions in sync:
   - `.agents/skills/delegate/SKILL.md` (Antigravity & OpenAI Codex)
   - `.claude/skills/delegate/SKILL.md` (Claude Code)
3. Open a Pull Request targeting `develop`.
4. Never push directly to `main` or force-push shared branches.
