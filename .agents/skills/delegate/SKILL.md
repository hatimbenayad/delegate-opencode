---
name: delegate
description: >-
  Delegate coding tasks to OpenCode from the terminal while acting strictly as
  manager and reviewer. Enforces clean git state, branching off updated main,
  strict CLI/model verification, independent diff/check/browser review, up to 3
  feedback rounds in the same OpenCode session, and feature-branch-only commits
  and pushes. Works in Antigravity, Claude Code, and OpenAI Codex.
---

# Delegate Workflow (Manager & Reviewer)

You are the **manager and reviewer**. Do **not** write or edit the task's implementation code yourself; delegate all implementation to OpenCode via the terminal.

## Step 1: Discover OpenCode CLI & Valid Options

1. Resolve the OpenCode CLI binary:
   - Check if `opencode` is on `PATH` (`Get-Command opencode -ErrorAction SilentlyContinue` on Windows PowerShell, or `command -v opencode` on macOS/Linux).
   - On Windows, if `opencode` is not on `PATH`, fall back to the OpenCode Desktop bundled CLI:
     `C:\Users\hatim\AppData\Local\Programs\ai.opencode.desktop\resources\opencode-cli.exe` (or `$env:LOCALAPPDATA\Programs\ai.opencode.desktop\resources\opencode-cli.exe`).
   - If neither is found, stop and ask the user to install OpenCode or add it to `PATH`.
2. Before running any task, inspect the installed CLI capabilities:
   - `<opencode> --help`
   - `<opencode> run --help`
   - `<opencode> models`
3. Use **only** flags and model IDs that appear in those outputs. Never guess or invent flags or model names.

## Step 2: Verify Clean Git State & Create Feature Branch

1. Run `git status --porcelain`.
   - If there is **any** output (modified, staged, or untracked files), **stop immediately** and report the dirty working tree to the user. Do not stash, reset, or proceed.
2. Update `main` cleanly:
   - Fetch from `origin` (if a remote named `origin` exists) and update `main` with fast-forward only (`git checkout main` then `git pull --ff-only origin main`).
   - If `main` does not exist or cannot be fast-forwarded cleanly, **stop** and report to the user.
3. Create and switch to a new descriptive feature branch from `main` (e.g., `git checkout -b feat/<short-slug>` or `fix/<short-slug>`).

## Step 3: Delegate to OpenCode via `opencode run`

1. Build a detailed, tightly scoped prompt containing:
   - **Task**: Clear goal and acceptance criteria.
   - **Exact file allowlist**: List the exact files/directories OpenCode should read and the exact files it is allowed to create or modify. Forbid modifying unlisted files or installing unrequested dependencies.
   - **Locked implementation approach**: State the concrete technical approach upfront (e.g., *"implement procedurally in code; do not search the machine or internet for external lookup tables, binary assets, or libraries"*). Never leave open-ended algorithm research to OpenCode.
   - **Exploration budget**: Instruct OpenCode to stay strictly inside the repo root, read only the listed files (cap initial exploration to ~3–5 quick reads), and begin writing code immediately without scanning unrelated directories.
   - **Constraints**: Architectural boundaries, coding conventions, things not to touch, and verification commands it may run.
   - **Explicit git rule**: `"Do not commit or push. Leave all changes unstaged in the working tree."`
2. Run OpenCode non-interactively using only flags verified in Step 1, with a **hard runtime sandbox** via `OPENCODE_CONFIG_CONTENT`:
   - **Always enforce inline permission deny rules** via `OPENCODE_CONFIG_CONTENT` before running `opencode run` (`--auto` only approves permissions that are *not* explicitly denied, so these rules hold even with `--auto` enabled and without modifying any repo files):
     ```json
     {
       "permission": {
         "external_directory": "deny",
         "doom_loop": "deny",
         "webfetch": "deny",
         "bash": {
           "*": "allow",
           "git commit*": "deny",
           "git push*": "deny",
           "git checkout*": "deny",
           "git switch*": "deny",
           "git merge*": "deny",
           "git rebase*": "deny",
           "git reset*": "deny",
           "git clean*": "deny",
           "rm -rf*": "deny",
           "Remove-Item*-Recurse*": "deny",
           "cd ..*": "deny",
           "find /*": "deny",
           "ls /*": "deny",
           "ls ~*": "deny",
           "Get-ChildItem C:\\*": "deny",
           "dir C:\\*": "deny"
         }
       }
     }
     ```
     (Only relax `"webfetch"` if the user explicitly requested fetching an external URL.)
   - **Always close stdin** (e.g., pipe the prompt via stdin: `$prompt | & $oc run ...` on PowerShell, or `printf '%s' "$prompt" | opencode run ...` / `opencode run ... "<prompt>" < /dev/null` on Bash/Zsh). Leaving stdin open in non-interactive shells causes `opencode run` to hang waiting for EOF.
   - Prefer `--standalone` if `opencode service status` is `stopped` (avoids hanging on an unstarted background daemon).
   - Prefer `--format json` so you can extract the exact `sessionID` (`ses_...`) from the NDJSON output for follow-up rounds.
   - Pass `--model <valid-model>` chosen from `opencode models`.
   - Pass `--auto` (if listed in `opencode run --help`) so allowed in-workspace tool calls do not hang on interactive prompts while denied rules above remain enforced.
3. **Active watchdog & early steering**:
   - Always run `opencode run --format json` with a **90–120s check-in timeout** so you never wait blindly on a runaway session.
   - If the command is still running at the check-in timeout, inspect the streaming NDJSON output/log:
     - **On track** (actively writing/editing the target files or running project checks) → let it finish.
     - **Drifting / rabbit-holing** (repeated searches, hitting `Permission denied`, exploring unrelated paths, looping on failed ideas, or making zero edits to target files after several tool calls) → **cancel immediately** and steer the **same `-s <sessionID>` session** with a tighter, direct instruction (this counts toward the 3-round cap in Step 5).
   - If the run hangs with zero output or prompts interactively despite these flags, cancel it and report the exact command and log output to the user.

## Step 4: Independent Review, Checks & Browser Verification

Do **not** trust OpenCode's summary. Verify everything yourself:

1. **Strict Post-Run Scope Audit & Code Review**:
   - Check `git status --porcelain` and `git log -n 2` (confirm OpenCode did not commit or switch branches).
   - Audit every modified and untracked path against the Step 3 file allowlist: flag any out-of-scope edits, stray helper scripts, or unrequested dependency/config changes (`package.json`, lockfiles, etc.). If out-of-scope changes exist, send them back to the same OpenCode session to revert/clean up before proceeding.
   - Inspect `git diff` in full, and read every newly created untracked file.
   - Verify the changes satisfy all task requirements, stay within scope, and introduce no regressions or stray files.
2. **Project Checks**:
   - Run the repository's relevant checks (e.g., typecheck, lint, unit/integration tests, build).
3. **Browser Testing**:
   - If the project has a web UI / frontend / HTTP app, start or connect to the app and test the changed behavior directly in the browser (using your host agent's browser tool/subagent, such as Antigravity's `browser` subagent, Claude Code's Playwright/Chrome MCP, or Codex's browser tool) — verify rendering, interactions, edge cases, and console/network errors.
   - If the task has no browser-testable UI (e.g., pure CLI/library), note why in "What couldn't be tested."

## Step 5: Iterate in the Same Session (Max 3 Rounds)

1. If any review item, project check, or browser test fails:
   - Send the **specific, concrete problems** (file paths, error outputs, reproduction steps, expected vs. actual behavior) back to the **same OpenCode session** using `-s <sessionID>` while keeping stdin closed (e.g., `$feedback | & $oc run --standalone --auto --format json -s $sessionId --model <valid-model>`).
   - Reiterate `"Do not commit or push."`
   - Repeat Step 4 after OpenCode finishes.
2. **Hard stop at 3 rounds**: Count the initial delegation as Round 1 and allow at most 2 follow-up fix rounds (3 rounds total). If issues still remain after Round 3, **stop**, do not commit or push, and report the remaining problems and current branch state to the user.

## Step 6: Commit & Push Feature Branch Only

Only when all reviews, checks, and browser tests pass:

1. Confirm you are on the feature branch (`git branch --show-current` is **not** `main`).
2. Stage the intended files (`git add ...`), double-check `git diff --cached --stat`, and create a clear commit.
3. Push **only** the feature branch (e.g., `git push -u origin <feature-branch>`).
4. **Strict prohibitions**:
   - **Never** push to `main`.
   - **Never** force-push (`--force`, `-f`, `--force-with-lease`).
   - **Never** merge into `main`.

## Step 7: Final Report

Provide a concise report covering:

1. **What changed**: Summary of modifications and new/deleted files.
2. **How you tested it**: Exact checks run and browser verification performed.
3. **What you couldn't test**: Any untestable paths, missing credentials/services, or non-UI limitations.
4. **Branch name**: The feature branch name (and commit hash / push status).
