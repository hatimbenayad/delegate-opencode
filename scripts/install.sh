#!/usr/bin/env bash
set -euo pipefail

REPO="hatimbenayad/delegate-opencode"
BRANCH="main"
RAW_BASE="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

TARGET="all"
SCOPE="workspace"

usage() {
  cat <<EOF
Install the 'delegate' OpenCode skill for Antigravity, Claude Code, and OpenAI Codex.

Usage:
  ./install.sh [--target all|antigravity|claude|codex] [--global]

Options:
  --target <name>  Which agent runtime(s) to install for (default: all)
  --global         Install into your user home config instead of current project
  -h, --help       Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET="${2:-all}"
      shift 2
      ;;
    --global)
      SCOPE="global"
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage
      exit 1
      ;;
  esac
done

download() {
  local src="$1"
  local dest="$2"
  mkdir -p "$(dirname "$dest")"
  curl -fsSL "${RAW_BASE}/${src}" -o "$dest"
  echo "  -> Installed ${dest}"
}

install_agents() {
  if [[ "$SCOPE" == "global" ]]; then
    download ".agents/skills/delegate/SKILL.md" "${HOME}/.agents/skills/delegate/SKILL.md"
  else
    download ".agents/skills/delegate/SKILL.md" ".agents/skills/delegate/SKILL.md"
  fi
}

install_claude() {
  if [[ "$SCOPE" == "global" ]]; then
    download ".claude/skills/delegate/SKILL.md" "${HOME}/.claude/skills/delegate/SKILL.md"
    download ".claude/commands/delegate.md" "${HOME}/.claude/commands/delegate.md"
  else
    download ".claude/skills/delegate/SKILL.md" ".claude/skills/delegate/SKILL.md"
    download ".claude/commands/delegate.md" ".claude/commands/delegate.md"
  fi
}

echo "Installing delegate-opencode (target=${TARGET}, scope=${SCOPE})..."

case "$TARGET" in
  all)
    install_agents
    install_claude
    ;;
  antigravity|codex)
    install_agents
    ;;
  claude)
    install_claude
    ;;
  *)
    echo "Invalid target: ${TARGET} (expected: all, antigravity, claude, codex)" >&2
    exit 1
    ;;
esac

echo "Done! Invoke the workflow with /delegate <your task>."
