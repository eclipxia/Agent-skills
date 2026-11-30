<#
.SYNOPSIS
  Install the skills in this repo for Claude Code, Codex and OpenCode (Windows).

.DESCRIPTION
  Mirrors install.sh. By default each skill is linked into the destination
  with a directory junction (no admin rights or developer mode needed), so a
  `git pull` updates them in place. Use -Copy to copy instead.

.EXAMPLE
  .\scripts\install.ps1
  .\scripts\install.ps1 -Codex -OpenCode teaching-code
#>
[CmdletBinding()]
param(
  [string]$Dest,            # install here (default: $env:CLAUDE_SKILLS_DIR or ~\.claude\skills)
  [switch]$Project,         # install into .\.claude\skills of the current directory
  [switch]$Claude,          # also install into Claude Code (~\.claude\skills)
  [switch]$Codex,           # also install into Codex (~\.codex\skills or $env:CODEX_HOME\skills)
  [switch]$OpenCode,        # also install into OpenCode (~\.config\opencode\skills)
  [switch]$Copy,            # copy instead of linking
  [switch]$Force,           # replace a skill this script did not install (old one is backed up)
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Names = @()    # only these skills (default: all)
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$src = Join-Path $repoRoot 'skills'
$marker = '.installed-by-agent-skills'
$home_ = $HOME

# Several agents requested: run once per destination.
$targets = @()
if ($Claude)   { $targets += Join-Path $home_ '.claude\skills' }
if ($Codex)    { $targets += Join-Path $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $home_ '.codex' }) 'skills' }
if ($OpenCode) { $targets += Join-Path $(if ($env:XDG_CONFIG_HOME) { $env:XDG_CONFIG_HOME } else { Join-Path $home_ '.config' }) 'opencode\skills' }
if ($targets.Count -gt 0) {
  $rc = 0
  foreach ($t in $targets) {
    Write-Host "== $t"
    $fwd = @{ Dest = $t; Copy = $Copy; Force = $Force }
    & $PSCommandPath @fwd @Names
    if ($LASTEXITCODE) { $rc = 1 }
  }
  exit $rc
}

if (-not $Dest) {
  if ($Project) { $Dest = Join-Path (Get-Location) '.claude\skills' }
  elseif ($env:CLAUDE_SKILLS_DIR) { $Dest = $env:CLAUDE_SKILLS_DIR }
  else { $Dest = Join-Path $home_ '.claude\skills' }
}

# Every directory under skills\ that has a SKILL.md is a skill.
$available = @(Get-ChildItem $src -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } | ForEach-Object Name)
if ($available.Count -eq 0) { Write-Error "No skills found in $src"; exit 1 }

if ($Names.Count -eq 0) { $Names = $available }
else {
  foreach ($n in $Names) {
    if ($available -notcontains $n) { Write-Error "No such skill: $n (have: $($available -join ', '))"; exit 1 }
  }
}

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
$installed = 0; $current = 0; $skipped = 0

function Get-LinkTarget($path) {
  $item = Get-Item -LiteralPath $path -Force
  if ($item.LinkType) { return @($item.Target)[0] }
  return $null
}

# True when the path was put there by this repo's installer.
function Test-Ours($path) {
  $t = Get-LinkTarget $path
  if ($t) { return $t.StartsWith($src, [StringComparison]::OrdinalIgnoreCase) }
  $m = Join-Path $path $marker
  return (Test-Path $m) -and ((Get-Content $m -Raw).Trim() -eq $repoRoot)
}

function Remove-Entry($path) {
  # Remove a junction without touching its target; real folders recursively.
  if (Get-LinkTarget $path) { (Get-Item -LiteralPath $path -Force).Delete() }
  else { Remove-Item -LiteralPath $path -Recurse -Force }
}

foreach ($name in $Names) {
  $from = Join-Path $src $name
  $to = Join-Path $Dest $name

  if (Test-Path -LiteralPath $to) {
    $t = Get-LinkTarget $to
    if (-not $Copy -and $t -and ($t.TrimEnd('\') -ieq $from)) {
      Write-Host "ok       $name (already linked)"; $current++; continue
    }
    if (Test-Ours $to) { Remove-Entry $to }
    elseif ($Force) {
      # Keep backups outside the skills directory so they never load as skills
      $backupDir = ($Dest.TrimEnd('\', '/')) + '.bak'
      New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
      $backup = Join-Path $backupDir ("$name." + (Get-Date -Format 'yyyyMMddHHmmss'))
      Move-Item -LiteralPath $to -Destination $backup
      Write-Host "backup   $name -> $backup"
    }
    else {
      Write-Warning "skipped  $name ($to exists and was not installed by this repo; use -Force to replace it)"
      $skipped++; continue
    }
  }

  if ($Copy) {
    Copy-Item -LiteralPath $from -Destination $to -Recurse
    Set-Content -LiteralPath (Join-Path $to $marker) -Value $repoRoot -NoNewline
    Write-Host "copied   $name"
  } else {
    New-Item -ItemType Junction -Path $to -Target $from | Out-Null
    Write-Host "linked   $name"
  }
  $installed++
}

# Remove installs of skills that no longer exist in the repo, but only when
# installing everything and only ones this repo put there.
if ($Names.Count -eq $available.Count) {
  foreach ($entry in Get-ChildItem $Dest -Force -ErrorAction SilentlyContinue) {
    if ($available -contains $entry.Name) { continue }
    if (Test-Ours $entry.FullName) { Remove-Entry $entry.FullName; Write-Host "removed  $($entry.Name) (no longer in repo)" }
  }
}

Write-Host ""
Write-Host "Done: $installed installed, $current already current, $skipped skipped."
Write-Host "Destination: $Dest ($(if ($Copy) { 'copy' } else { 'link' }) mode)"
if ($skipped -gt 0) { exit 1 }
