# Installs the redesign-ui skill on Windows (PowerShell).
# Usage: .\install.ps1 [-Agent claude|opencode|codex|antigravity|all] [-Global] [-ProjectDir DIR] [-Uninstall]
param(
  [string]$Agent = "all",
  [switch]$Global,
  [string]$ProjectDir = (Get-Location).Path,
  [switch]$Uninstall
)
$ErrorActionPreference = "Stop"
$Skill = "redesign-ui"
$Src = Join-Path $PSScriptRoot "skills\$Skill"
if (-not (Test-Path (Join-Path $Src "SKILL.md"))) { throw "Cannot find $Src\SKILL.md" }

$project = @{
  claude      = ".claude\skills"
  opencode    = ".opencode\skills"
  codex       = ".codex\skills"
  antigravity = ".agent\skills"
}
$global = @{
  claude      = "$HOME\.claude\skills"
  opencode    = "$HOME\.config\opencode\skills"
  codex       = "$HOME\.codex\skills"
  antigravity = "$HOME\.gemini\antigravity\skills"
}
$agents = if ($Agent -eq "all") { $project.Keys } else { @($Agent) }

foreach ($a in $agents) {
  if (-not $project.ContainsKey($a)) { throw "Unknown agent: $a" }
  $dir = if ($Global) { $global[$a] } else { Join-Path $ProjectDir $project[$a] }
  $dest = Join-Path $dir $Skill
  if (Test-Path $dest) { Remove-Item $dest -Recurse -Force }
  if ($Uninstall) { Write-Host "removed   $dest"; continue }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  Copy-Item $Src $dest -Recurse
  Write-Host "installed $dest"
}
if (-not $Uninstall) { Write-Host "Done. Restart your agent session so it re-reads its skills." }
