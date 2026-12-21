<#
.SYNOPSIS
  Installs self-contained dev-workflow v3.0 for Antigravity and/or Claude Code
  on Windows, then runs check-deps.ps1 to verify the installed bundle.

.EXAMPLE
  .\scripts\install.ps1
  .\scripts\install.ps1 -Target antigravity
  .\scripts\install.ps1 -Target claude
#>
param(
  [ValidateSet('all', 'antigravity', 'claude')]
  [string]$Target = 'all'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

if ($Target -in @('all', 'antigravity')) {
  $agyDst = Join-Path $env:USERPROFILE '.gemini\config\plugins\dev-workflow'
  Write-Host "Installing Antigravity plugin -> $agyDst" -ForegroundColor Cyan
  New-Item -ItemType Directory -Force -Path $agyDst | Out-Null
  robocopy $repoRoot $agyDst /MIR /XD .git assets claude-code scripts /XF .gitignore .gitattributes /NFL /NDL /NJH /NJS /NC /NS | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "Antigravity install failed (robocopy exit $LASTEXITCODE)" }
  Write-Host "  [OK] Antigravity plugin synced." -ForegroundColor Green
}

if ($Target -in @('all', 'claude')) {
  $ccSrc = Join-Path $repoRoot 'claude-code'
  $ccHome = Join-Path $env:USERPROFILE '.claude'
  Write-Host "Installing Claude Code agents & skills -> $ccHome" -ForegroundColor Cyan
  New-Item -ItemType Directory -Force -Path (Join-Path $ccHome 'agents') | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $ccHome 'skills\dev-workflow\references') | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $ccHome 'skills\dev-git') | Out-Null
  New-Item -ItemType Directory -Force -Path (Join-Path $ccHome 'skills\roadmap-builder') | Out-Null

  Copy-Item (Join-Path $ccSrc 'agents\dev-*.md') (Join-Path $ccHome 'agents\') -Force
  Copy-Item (Join-Path $ccSrc 'skills\dev-workflow\SKILL.md') (Join-Path $ccHome 'skills\dev-workflow\SKILL.md') -Force
  Copy-Item (Join-Path $ccSrc 'skills\dev-workflow\references\*') (Join-Path $ccHome 'skills\dev-workflow\references\') -Force
  Copy-Item (Join-Path $ccSrc 'skills\dev-git\SKILL.md') (Join-Path $ccHome 'skills\dev-git\SKILL.md') -Force
  Copy-Item (Join-Path $ccSrc 'skills\roadmap-builder\SKILL.md') (Join-Path $ccHome 'skills\roadmap-builder\SKILL.md') -Force
  Write-Host "  [OK] Claude Code agents & skills synced." -ForegroundColor Green
}

& (Join-Path $PSScriptRoot 'check-deps.ps1') -Target $Target
exit $LASTEXITCODE
