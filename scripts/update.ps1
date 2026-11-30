<#
.SYNOPSIS
  Update the skills (Windows): pull the latest changes (rebase), then re-run
  install.ps1 so new skills appear and removed ones are cleaned up.

.DESCRIPTION
  Takes the same options as install.ps1 (pass -Copy again if you installed
  with it), plus -NoPull to skip the git step.
#>
[CmdletBinding()]
param(
  [switch]$NoPull,
  [string]$Dest,
  [switch]$Project,
  [switch]$Claude,
  [switch]$Codex,
  [switch]$OpenCode,
  [switch]$Copy,
  [switch]$Force,
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Names = @()
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

if (-not $NoPull) {
  git -C $repoRoot fetch --prune
  git -C $repoRoot rev-parse --abbrev-ref '@{upstream}' *> $null
  if ($LASTEXITCODE) {
    Write-Error "The current branch has no upstream to pull from. Set one (git branch --set-upstream-to=origin/main) or use -NoPull."
    exit 1
  }
  $old = git -C $repoRoot rev-parse HEAD
  git -C $repoRoot pull --rebase --autostash
  $new = git -C $repoRoot rev-parse HEAD
  if ($old -eq $new) { Write-Host "Already up to date." }
  else { Write-Host "Updated:"; git -C $repoRoot log --oneline "$old..$new" }
  Write-Host ""
}

$fwd = @{}
foreach ($k in 'Project', 'Claude', 'Codex', 'OpenCode', 'Copy', 'Force') {
  if ((Get-Variable $k).Value) { $fwd[$k] = $true }
}
if ($Dest) { $fwd['Dest'] = $Dest }
& (Join-Path $PSScriptRoot 'install.ps1') @fwd @Names
exit $LASTEXITCODE
