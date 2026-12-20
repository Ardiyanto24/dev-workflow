<#
.SYNOPSIS
  Checks whether dev-workflow, dev-git, subagents, and all required third-party
  supporting skills are installed for Antigravity and/or Claude Code.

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

$requiredDeps = @(
  @{ Name = 'spec-driven-development';     UsedBy = 'dev-planner';                       Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'interview-me';                UsedBy = 'dev-planner';                       Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'planning-and-task-breakdown'; UsedBy = 'dev-planner';                       Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'documentation-and-adrs';      UsedBy = 'dev-planner, executor, reviewer';   Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'incremental-implementation';  UsedBy = 'dev-executor';                      Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'debugging-and-error-recovery';UsedBy = 'dev-executor';                      Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'security-and-hardening';      UsedBy = 'dev-reviewer';                      Source = 'addyosmani/agent-skills';         Url = 'https://github.com/addyosmani/agent-skills' },
  @{ Name = 'ponytail';                    UsedBy = 'dev-executor';                      Source = 'DietrichGebert/ponytail';         Url = 'https://github.com/DietrichGebert/ponytail' },
  @{ Name = 'ponytail-review';             UsedBy = 'dev-reviewer';                      Source = 'DietrichGebert/ponytail';         Url = 'https://github.com/DietrichGebert/ponytail' },
  @{ Name = 'security-audit';              UsedBy = 'dev-reviewer';                      Source = 'cloudflare/security-audit-skill'; Url = 'https://github.com/cloudflare/security-audit-skill' }
)

function Find-SkillInRoots {
  param([string]$SkillName, [string[]]$Roots)
  foreach ($root in $Roots) {
    if (-not (Test-Path $root)) { continue }
    $direct = Join-Path $root "$SkillName\SKILL.md"
    if (Test-Path $direct) { return $direct }
  }
  return $null
}

$overallMissing = 0

if ($Target -in @('all', 'antigravity')) {
  Write-Host "`n=== Antigravity Dependency Check ===" -ForegroundColor Cyan
  $agyBase = Join-Path $env:USERPROFILE '.gemini\config'
  $agyPlugin = Join-Path $agyBase 'plugins\dev-workflow'

  # Collect skill roots: ~/.gemini/config/skills, ~/.agents/skills, and every installed plugin's skills/
  $agyRoots = @(
    (Join-Path $agyBase 'skills'),
    (Join-Path $env:USERPROFILE '.agents\skills')
  )
  $pluginsDir = Join-Path $agyBase 'plugins'
  if (Test-Path $pluginsDir) {
    Get-ChildItem -Path $pluginsDir -Directory | ForEach-Object {
      $ps = Join-Path $_.FullName 'skills'
      if (Test-Path $ps) { $agyRoots += $ps }
    }
  }

  # Core dev-workflow installation check
  $coreItems = @(
    @{ Label = 'plugin: dev-workflow/plugin.json';         Path = (Join-Path $agyPlugin 'plugin.json') },
    @{ Label = 'skill:  dev-workflow';                     Path = (Join-Path $agyPlugin 'skills\dev-workflow\SKILL.md') },
    @{ Label = 'skill:  dev-git';                          Path = (Join-Path $agyPlugin 'skills\dev-git\SKILL.md') },
    @{ Label = 'skill:  roadmap-builder';                  Path = (Join-Path $agyPlugin 'skills\roadmap-builder\SKILL.md') },
    @{ Label = 'agent:  dev-planner';                      Path = (Join-Path $agyPlugin 'agents\dev-planner.md') },
    @{ Label = 'agent:  dev-executor';                     Path = (Join-Path $agyPlugin 'agents\dev-executor.md') },
    @{ Label = 'agent:  dev-reviewer';                     Path = (Join-Path $agyPlugin 'agents\dev-reviewer.md') }
  )
  Write-Host "`n[Core Bundle]" -ForegroundColor White
  foreach ($item in $coreItems) {
    if (Test-Path $item.Path) {
      Write-Host ("  [OK]      {0}" -f $item.Label) -ForegroundColor Green
    } else {
      Write-Host ("  [MISSING] {0}" -f $item.Label) -ForegroundColor Red
      $overallMissing++
    }
  }

  Write-Host "`n[Required Third-Party Skills]" -ForegroundColor White
  $missingSources = @{}
  foreach ($dep in $requiredDeps) {
    $found = Find-SkillInRoots -SkillName $dep.Name -Roots $agyRoots
    if ($found) {
      Write-Host ("  [OK]      {0,-30} ({1})" -f $dep.Name, $dep.UsedBy) -ForegroundColor Green
    } else {
      Write-Host ("  [MISSING] {0,-30} ({1}) <- {2}" -f $dep.Name, $dep.UsedBy, $dep.Source) -ForegroundColor Red
      $missingSources[$dep.Source] = $dep.Url
      $overallMissing++
    }
  }

  # Warn if antislop always-on plugin rule exists
  $antislopRule = Join-Path $agyBase 'plugins\antislop\rules\antislop.md'
  if (Test-Path $antislopRule) {
    Write-Host "`n  [NOTE]    antislop plugin detected at ~/.gemini/config/plugins/antislop." -ForegroundColor Yellow
    Write-Host "            Keep the antislop plugin disabled in Antigravity Customizations so its always-on rule does not interrupt /dev-workflow." -ForegroundColor Yellow
  }

  if ($missingSources.Count -gt 0) {
    Write-Host "`n  Install missing Antigravity dependencies from:" -ForegroundColor Yellow
    foreach ($k in $missingSources.Keys) {
      Write-Host ("    - {0}: {1}" -f $k, $missingSources[$k]) -ForegroundColor Yellow
    }
  }
}

if ($Target -in @('all', 'claude')) {
  Write-Host "`n=== Claude Code Dependency Check ===" -ForegroundColor Cyan
  $ccBase = Join-Path $env:USERPROFILE '.claude'
  $ccRoots = @(
    (Join-Path $ccBase 'skills'),
    (Join-Path $env:USERPROFILE '.agents\skills')
  )

  $coreItems = @(
    @{ Label = 'skill:  dev-workflow';                     Path = (Join-Path $ccBase 'skills\dev-workflow\SKILL.md') },
    @{ Label = 'skill:  dev-git';                          Path = (Join-Path $ccBase 'skills\dev-git\SKILL.md') },
    @{ Label = 'skill:  roadmap-builder';                  Path = (Join-Path $ccBase 'skills\roadmap-builder\SKILL.md') },
    @{ Label = 'agent:  dev-planner';                      Path = (Join-Path $ccBase 'agents\dev-planner.md') },
    @{ Label = 'agent:  dev-executor';                     Path = (Join-Path $ccBase 'agents\dev-executor.md') },
    @{ Label = 'agent:  dev-reviewer';                     Path = (Join-Path $ccBase 'agents\dev-reviewer.md') }
  )
  Write-Host "`n[Core Bundle]" -ForegroundColor White
  foreach ($item in $coreItems) {
    if (Test-Path $item.Path) {
      Write-Host ("  [OK]      {0}" -f $item.Label) -ForegroundColor Green
    } else {
      Write-Host ("  [MISSING] {0}" -f $item.Label) -ForegroundColor Red
      $overallMissing++
    }
  }

  Write-Host "`n[Required Third-Party Skills]" -ForegroundColor White
  $missingSources = @{}
  foreach ($dep in $requiredDeps) {
    $found = Find-SkillInRoots -SkillName $dep.Name -Roots $ccRoots
    if ($found) {
      Write-Host ("  [OK]      {0,-30} ({1})" -f $dep.Name, $dep.UsedBy) -ForegroundColor Green
    } else {
      Write-Host ("  [MISSING] {0,-30} ({1}) <- {2}" -f $dep.Name, $dep.UsedBy, $dep.Source) -ForegroundColor Red
      $missingSources[$dep.Source] = $dep.Url
      $overallMissing++
    }
  }

  if ($missingSources.Count -gt 0) {
    Write-Host "`n  Install missing Claude Code dependencies from:" -ForegroundColor Yellow
    foreach ($k in $missingSources.Keys) {
      Write-Host ("    - {0}: {1}" -f $k, $missingSources[$k]) -ForegroundColor Yellow
    }
  }
}

Write-Host ""
if ($overallMissing -eq 0) {
  Write-Host "ALL CHECKS PASSED: dev-workflow and all 10 required third-party skills are ready." -ForegroundColor Green
  exit 0
} else {
  Write-Host ("MISSING ITEMS DETECTED: {0} item(s) missing. See output above." -f $overallMissing) -ForegroundColor Red
  exit 1
}
