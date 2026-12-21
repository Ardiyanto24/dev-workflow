<#
.SYNOPSIS
  Verifies that dev-workflow (zero-dependency v3.0 core bundle + internal
  reference modules) is installed properly for Antigravity and/or Claude Code.

.EXAMPLE
  .\scripts\check-deps.ps1
  .\scripts\check-deps.ps1 -Target antigravity
  .\scripts\check-deps.ps1 -Target claude
#>
param(
  [ValidateSet('all', 'antigravity', 'claude')]
  [string]$Target = 'all'
)

$ErrorActionPreference = 'Stop'

$internalRefs = @(
  'contracts.md',
  'overnight-mode.md',
  'release-checklist.md',
  'plan-kit.md',
  'clean-execution.md',
  'debug-protocol.md',
  'adr-guide.md',
  'review-kit.md',
  'security-review.md',
  'security-auth-protocol.md',
  'security-ai-llm.md'
)

$overallMissing = 0

function Test-BundleFiles {
  param([string]$SectionTitle, [array]$Items)
  Write-Host "`n[$SectionTitle]" -ForegroundColor White
  foreach ($item in $Items) {
    if (Test-Path $item.Path) {
      Write-Host ("  [OK]      {0}" -f $item.Label) -ForegroundColor Green
    } else {
      Write-Host ("  [MISSING] {0}" -f $item.Label) -ForegroundColor Red
      $script:overallMissing++
    }
  }
}

if ($Target -in @('all', 'antigravity')) {
  Write-Host "`n=== Antigravity Install Verification (Zero-Dependency v3.0) ===" -ForegroundColor Cyan
  $agyBase = Join-Path $env:USERPROFILE '.gemini\config'
  $agyPlugin = Join-Path $agyBase 'plugins\dev-workflow'

  $coreItems = @(
    @{ Label = 'plugin: dev-workflow/plugin.json'; Path = (Join-Path $agyPlugin 'plugin.json') },
    @{ Label = 'skill:  dev-workflow';             Path = (Join-Path $agyPlugin 'skills\dev-workflow\SKILL.md') },
    @{ Label = 'skill:  dev-git';                  Path = (Join-Path $agyPlugin 'skills\dev-git\SKILL.md') },
    @{ Label = 'skill:  roadmap-builder';          Path = (Join-Path $agyPlugin 'skills\roadmap-builder\SKILL.md') },
    @{ Label = 'agent:  dev-planner';              Path = (Join-Path $agyPlugin 'agents\dev-planner.md') },
    @{ Label = 'agent:  dev-executor';             Path = (Join-Path $agyPlugin 'agents\dev-executor.md') },
    @{ Label = 'agent:  dev-reviewer';             Path = (Join-Path $agyPlugin 'agents\dev-reviewer.md') }
  )
  Test-BundleFiles -SectionTitle 'Core Bundle' -Items $coreItems

  $refItems = $internalRefs | ForEach-Object {
    @{ Label = "ref:    $_"; Path = (Join-Path $agyPlugin "skills\dev-workflow\references\$_") }
  }
  Test-BundleFiles -SectionTitle 'Internal Reference Modules' -Items $refItems

  $antislopRule = Join-Path $agyBase 'plugins\antislop\rules\antislop.md'
  if (Test-Path $antislopRule) {
    Write-Host "`n  [NOTE]    antislop plugin detected at ~/.gemini/config/plugins/antislop." -ForegroundColor Yellow
    Write-Host "            Keep the antislop plugin disabled in Antigravity Customizations so its always-on rule does not interrupt /dev-workflow." -ForegroundColor Yellow
  }
}

if ($Target -in @('all', 'claude')) {
  Write-Host "`n=== Claude Code Install Verification (Zero-Dependency v3.0) ===" -ForegroundColor Cyan
  $ccBase = Join-Path $env:USERPROFILE '.claude'

  $coreItems = @(
    @{ Label = 'skill:  dev-workflow';    Path = (Join-Path $ccBase 'skills\dev-workflow\SKILL.md') },
    @{ Label = 'skill:  dev-git';         Path = (Join-Path $ccBase 'skills\dev-git\SKILL.md') },
    @{ Label = 'skill:  roadmap-builder'; Path = (Join-Path $ccBase 'skills\roadmap-builder\SKILL.md') },
    @{ Label = 'agent:  dev-planner';     Path = (Join-Path $ccBase 'agents\dev-planner.md') },
    @{ Label = 'agent:  dev-executor';    Path = (Join-Path $ccBase 'agents\dev-executor.md') },
    @{ Label = 'agent:  dev-reviewer';    Path = (Join-Path $ccBase 'agents\dev-reviewer.md') }
  )
  Test-BundleFiles -SectionTitle 'Core Bundle' -Items $coreItems

  $refItems = $internalRefs | ForEach-Object {
    @{ Label = "ref:    $_"; Path = (Join-Path $ccBase "skills\dev-workflow\references\$_") }
  }
  Test-BundleFiles -SectionTitle 'Internal Reference Modules' -Items $refItems
}

Write-Host ""
if ($overallMissing -eq 0) {
  Write-Host "ALL CHECKS PASSED: dev-workflow v3.0 is self-contained (zero third-party dependencies) and ready." -ForegroundColor Green
  exit 0
} else {
  Write-Host ("MISSING ITEMS DETECTED: {0} item(s) missing. Run .\scripts\install.ps1 to sync." -f $overallMissing) -ForegroundColor Red
  exit 1
}
