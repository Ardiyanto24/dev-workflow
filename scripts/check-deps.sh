#!/usr/bin/env bash
# Verifies that dev-workflow (zero-dependency v3.0 core bundle + internal
# reference modules) is installed properly for Antigravity and/or Claude Code.
# Usage: ./scripts/check-deps.sh [all|antigravity|claude]

set -euo pipefail

TARGET="${1:-all}"
OVERALL_MISSING=0

INTERNAL_REFS=(
  "contracts.md"
  "overnight-mode.md"
  "release-checklist.md"
  "plan-kit.md"
  "clean-execution.md"
  "debug-protocol.md"
  "adr-guide.md"
  "review-kit.md"
  "security-review.md"
  "security-auth-protocol.md"
  "security-ai-llm.md"
)

check_file() {
  local label="$1"
  local path="$2"
  if [[ -f "$path" ]]; then
    printf "  [OK]      %s\n" "$label"
  else
    printf "  [MISSING] %s\n" "$label"
    OVERALL_MISSING=$((OVERALL_MISSING + 1))
  fi
}

if [[ "$TARGET" == "all" || "$TARGET" == "antigravity" ]]; then
  echo ""
  echo "=== Antigravity Install Verification (Zero-Dependency v3.0) ==="
  AGY_BASE="$HOME/.gemini/config"
  AGY_PLUGIN="$AGY_BASE/plugins/dev-workflow"

  echo ""
  echo "[Core Bundle]"
  check_file "plugin: dev-workflow/plugin.json" "$AGY_PLUGIN/plugin.json"
  check_file "skill:  dev-workflow"             "$AGY_PLUGIN/skills/dev-workflow/SKILL.md"
  check_file "skill:  dev-git"                  "$AGY_PLUGIN/skills/dev-git/SKILL.md"
  check_file "skill:  roadmap-builder"          "$AGY_PLUGIN/skills/roadmap-builder/SKILL.md"
  check_file "agent:  dev-planner"              "$AGY_PLUGIN/agents/dev-planner.md"
  check_file "agent:  dev-executor"             "$AGY_PLUGIN/agents/dev-executor.md"
  check_file "agent:  dev-reviewer"             "$AGY_PLUGIN/agents/dev-reviewer.md"

  echo ""
  echo "[Internal Reference Modules]"
  for ref in "${INTERNAL_REFS[@]}"; do
    check_file "ref:    $ref" "$AGY_PLUGIN/skills/dev-workflow/references/$ref"
  done

  if [[ -f "$AGY_BASE/plugins/antislop/rules/antislop.md" ]]; then
    echo ""
    echo "  [NOTE]    antislop plugin detected at ~/.gemini/config/plugins/antislop."
    echo "            Keep it disabled in Antigravity Customizations so its always-on rule does not interrupt /dev-workflow."
  fi
fi

if [[ "$TARGET" == "all" || "$TARGET" == "claude" ]]; then
  echo ""
  echo "=== Claude Code Install Verification (Zero-Dependency v3.0) ==="
  CC_BASE="$HOME/.claude"

  echo ""
  echo "[Core Bundle]"
  check_file "skill:  dev-workflow"    "$CC_BASE/skills/dev-workflow/SKILL.md"
  check_file "skill:  dev-git"         "$CC_BASE/skills/dev-git/SKILL.md"
  check_file "skill:  roadmap-builder" "$CC_BASE/skills/roadmap-builder/SKILL.md"
  check_file "agent:  dev-planner"     "$CC_BASE/agents/dev-planner.md"
  check_file "agent:  dev-executor"    "$CC_BASE/agents/dev-executor.md"
  check_file "agent:  dev-reviewer"    "$CC_BASE/agents/dev-reviewer.md"

  echo ""
  echo "[Internal Reference Modules]"
  for ref in "${INTERNAL_REFS[@]}"; do
    check_file "ref:    $ref" "$CC_BASE/skills/dev-workflow/references/$ref"
  done
fi

echo ""
if [[ "$OVERALL_MISSING" -eq 0 ]]; then
  echo "ALL CHECKS PASSED: dev-workflow v3.0 is self-contained (zero third-party dependencies) and ready."
  exit 0
else
  echo "MISSING ITEMS DETECTED: $OVERALL_MISSING item(s) missing. Run ./scripts/install.sh to sync."
  exit 1
fi
