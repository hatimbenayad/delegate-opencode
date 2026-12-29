# delegate-opencode

> **Turn Antigravity, Claude Code, or OpenAI Codex into a strict Engineering Manager & Code Reviewer that delegates implementation to OpenCode via the terminal.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Works with Antigravity](https://img.shields.io/badge/Antigravity-Ready-6366f1.svg)](#antigravity)
[![Works with Claude Code](https://img.shields.io/badge/Claude%20Code-Ready-d97706.svg)](#claude-code)
[![Works with OpenAI Codex](https://img.shields.io/badge/OpenAI%20Codex-Ready-10b981.svg)](#openai-codex)
[![Gitflow](https://img.shields.io/badge/Workflow-Gitflow-0ea5e9.svg)](#gitflow-workflow)

---

## Quick Navigation

- [What It Does](#what-it-does)
- [Supported Agents](#supported-agents)
- [Quick Start & Installation](#quick-start--installation)
- [Usage](#usage)
- [How the 7-Step Loop Works](#how-the-7-step-loop-works)
- [Repository Structure](#repository-structure)
- [Non-Interactive OpenCode Tips](#non-interactive-opencode-tips)
- [Gitflow Workflow](#gitflow-workflow)
- [License](#license)

---

## What It Does

When you invoke `/delegate <task>`, your primary AI agent **does not write the implementation code itself**. Instead, it acts as a disciplined manager and reviewer:

1. **Verifies real CLI flags & models** (`opencode --help`, `opencode run --help`, `opencode models`) — never hallucinates flags or model IDs.
2. **Enforces clean Git hygiene** — stops if `git status` is dirty, updates `main`, and creates a fresh feature branch.
3. **Delegates with a locked, scoped prompt** — passes an exact file allowlist, a locked technical approach (preventing research rabbit holes), an exploration read cap, constraints, and `"Do not commit or push"` via `opencode run`.
4. **Independently audits scope, reviews & tests** — ignores OpenCode's self-report; audits `git status --porcelain` against the file allowlist (catching stray files or unrequested dependency changes), reads the full `git diff` and new files, runs project checks, and tests UI behavior in the browser.
5. **Iterates in the same OpenCode session** — sends concrete bugs back via `-s <sessionID>`, stopping after **3 rounds max** to report back to you.
6. **Pushes safely** — commits and pushes **only** the feature branch. Never pushes to `main`, force-pushes, or merges.
7. **Reports clearly** — summarizes what changed, how it was tested, what couldn't be tested, and the branch name.

---

## Supported Agents

| Agent Runtime | Skill / Command Location | How to Invoke |
| :--- | :--- | :--- |
| **Google Antigravity** | `.agents/skills/delegate/SKILL.md` | `/delegate <your task>` |
| **Claude Code** | `.claude/skills/delegate/SKILL.md` & `.claude/commands/delegate.md` | `/delegate <your task>` |
| **OpenAI Codex** | `.agents/skills/delegate/SKILL.md` & `AGENTS.md` | `$delegate <your task>` or ask Codex to use the `delegate` skill |

---

## Quick Start & Installation

### Prerequisites
- [OpenCode CLI](https://opencode.ai) installed (`opencode` on `PATH`, or OpenCode Desktop on Windows).
- Git configured in your project repository.

### One-Line Install (Recommended)

Run from the root of any project repository (add `--global` / `-Global` to install for all projects):

#### macOS / Linux (Bash / Zsh)
```bash
curl -fsSL https://raw.githubusercontent.com/hatimbenayad/delegate-opencode/main/scripts/install.sh | bash
```

Install for a single runtime only (`antigravity`, `claude`, or `codex`):
```bash
curl -fsSL https://raw.githubusercontent.com/hatimbenayad/delegate-opencode/main/scripts/install.sh | bash -s -- --target claude
```

#### Windows (PowerShell)
```powershell
irm https://raw.githubusercontent.com/hatimbenayad/delegate-opencode/main/scripts/install.ps1 | iex
```

Or download and target a specific runtime (`all`, `antigravity`, `claude`, `codex`):
```powershell
iwr https://raw.githubusercontent.com/hatimbenayad/delegate-opencode/main/scripts/install.ps1 -OutFile install.ps1
.\install.ps1 -Target all
```

### Manual Installation

<details>
<summary id="antigravity"><strong>Antigravity</strong></summary>

Copy `.agents/skills/delegate/SKILL.md` into your project's `.agents/skills/delegate/SKILL.md` (or globally to `~/.gemini/config/skills/delegate/SKILL.md`).
</details>

<details>
<summary id="claude-code"><strong>Claude Code</strong></summary>

Copy `.claude/skills/delegate/SKILL.md` and `.claude/commands/delegate.md` into your project's `.claude/` folder (or `~/.claude/` for global access).
</details>

<details>
<summary id="openai-codex"><strong>OpenAI Codex</strong></summary>

Copy `.agents/skills/delegate/SKILL.md` (and optionally `AGENTS.md`) into your project root (or `~/.agents/skills/delegate/SKILL.md` globally).
</details>

---

## Usage

Once installed, trigger the workflow in your agent chat:

```text
/delegate Add dark mode toggle to the settings page, persist the preference in localStorage, and add unit tests.
```

Your agent will automatically:
- Check `opencode --help`, `opencode run --help`, and `opencode models`
- Verify a clean `git status` and branch off updated `main`
- Delegate implementation to OpenCode
- Review every diff, run your test/lint/build suite, and verify in the browser
- Iterate up to 3 rounds in the same OpenCode session if anything fails
- Commit and push the feature branch and deliver a structured summary

---

## How the 7-Step Loop Works

```mermaid
flowchart TD
    A["1. Inspect OpenCode CLI & Models"] --> B{"2. Clean git status?"}
    B -- No --> STOP1["Stop & Report Dirty Tree"]
    B -- Yes --> C["Update main & Create Feature Branch"]
    C --> D["3. Run opencode run (Do not commit/push)"]
    D --> E["4. Review Diff, Run Checks & Test in Browser"]
    E --> F{"Passes all checks?"}
    F -- Yes --> G["6. Commit & Push Feature Branch Only"]
    G --> H["7. Final Report"]
    F -- No --> I{"Round < 3?"}
    I -- Yes --> J["5. Send Specific Issues to -s sessionID"]
    J --> E
    I -- No --> STOP2["Stop After 3 Rounds & Report to User"]
```

---

## Repository Structure

```text
delegate-opencode/
├── .agents/skills/delegate/SKILL.md   # Canonical skill (Antigravity, Codex, Agent Skills spec)
├── .claude/skills/delegate/SKILL.md   # Claude Code skill
├── .claude/commands/delegate.md       # Claude Code /delegate slash command
├── AGENTS.md                          # Universal agent guidelines (Codex / Antigravity / OpenCode)
├── CLAUDE.md                          # Claude Code entrypoint
├── scripts/
│   ├── install.sh                     # macOS / Linux installer
│   └── install.ps1                    # Windows PowerShell installer
├── CONTRIBUTING.md                    # Gitflow branching & PR guide
├── LICENSE                            # MIT License
└── README.md                          # Documentation
```

---

## Non-Interactive OpenCode Tips

Lessons baked directly into the skill from real-world testing:

- **Hard runtime sandbox (`OPENCODE_CONFIG_CONTENT`):** Even with `--auto`, OpenCode respects explicit `"deny"` rules. Every run sets inline `OPENCODE_CONFIG_CONTENT` denying `external_directory`, `doom_loop`, `webfetch`, and risky git/recursive-delete/parent-crawl `bash` commands — keeping OpenCode strictly inside the repo without touching project config files.
- **Close stdin to prevent hangs:** In non-interactive shells (especially Windows PowerShell), `opencode run` waits for EOF on stdin. Always pipe your prompt (`$prompt | & $oc run ...`) or pass empty stdin (`"" | ...` / `< /dev/null`).
- **Windows Desktop CLI fallback:** If `opencode` is not on `PATH`, the skill checks `$env:LOCALAPPDATA\Programs\ai.opencode.desktop\resources\opencode-cli.exe`.
- **Standalone mode:** When `opencode service status` is `stopped`, `--standalone` starts an isolated server cleanly.
- **Active NDJSON watchdog:** Run `opencode run --format json` with a 90–120s check-in timeout; if the streaming NDJSON log shows OpenCode rabbit-holing instead of editing target files, cancel early and steer the same `-s <sessionID>` session.
- **Reliable session reuse:** `--format json` outputs NDJSON containing `"sessionID":"ses_..."`, enabling exact follow-up rounds with `-s <sessionID>`.

---

## Gitflow Workflow

This repository follows **Gitflow**:
- `main` — stable, tagged releases (`v1.0.0`, etc.)
- `develop` — active integration branch
- `feat/*`, `fix/*`, `release/*`, `hotfix/*` — short-lived working branches

See [CONTRIBUTING.md](./CONTRIBUTING.md) for full branching and PR conventions.

---

## License

[MIT](./LICENSE) © 2026 Hatim Benayad
