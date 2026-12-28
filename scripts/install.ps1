<#
.SYNOPSIS
  Install the 'delegate' OpenCode skill for Antigravity, Claude Code, and OpenAI Codex.
.PARAMETER Target
  Which agent runtime(s) to install for: all, antigravity, claude, or codex. Defaults to 'all'.
.PARAMETER Global
  Install into your user home config instead of the current workspace directory.
#>
param(
  [ValidateSet("all", "antigravity", "claude", "codex")]
  [string]$Target = "all",
  [switch]$Global
)

$ErrorActionPreference = "Stop"
$Repo = "hatimbenayad/delegate-opencode"
$Branch = "main"
$RawBase = "https://raw.githubusercontent.com/$Repo/$Branch"

function Save-RemoteFile {
  param([string]$RelativeSource, [string]$Destination)
  $dir = Split-Path -Parent $Destination
  if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }
  Invoke-WebRequest -Uri "$RawBase/$RelativeSource" -OutFile $Destination -UseBasicParsing
  Write-Host "  -> Installed $Destination"
}

function Install-AgentsSkill {
  $base = if ($Global) { Join-Path $env:USERPROFILE ".agents" } else { ".agents" }
  Save-RemoteFile ".agents/skills/delegate/SKILL.md" (Join-Path $base "skills\delegate\SKILL.md")
}

function Install-ClaudeSkill {
  $base = if ($Global) { Join-Path $env:USERPROFILE ".claude" } else { ".claude" }
  Save-RemoteFile ".claude/skills/delegate/SKILL.md" (Join-Path $base "skills\delegate\SKILL.md")
  Save-RemoteFile ".claude/commands/delegate.md" (Join-Path $base "commands\delegate.md")
}

$scopeLabel = if ($Global) { "global" } else { "workspace" }
Write-Host "Installing delegate-opencode (target=$Target, scope=$scopeLabel)..."

switch ($Target) {
  "all"         { Install-AgentsSkill; Install-ClaudeSkill }
  "antigravity" { Install-AgentsSkill }
  "codex"       { Install-AgentsSkill }
  "claude"      { Install-ClaudeSkill }
}

Write-Host "Done! Invoke the workflow with /delegate <your task>."
