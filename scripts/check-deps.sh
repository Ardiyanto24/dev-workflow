#!/usr/bin/env bash
# Checks whether dev-workflow, dev-git, subagents, and all required third-party
# supporting skills are installed for Antigravity and/or Claude Code.
# Usage: ./scripts/check-deps.sh [all|antigravity|claude]

set -euo pipefail

TARGET="${1:-all}"
OVERALL_MISSING=0

REQUIRED_DEPS=(
  "spec-driven-development|dev-planner|addyosmani/agent-skills"
  "interview-me|dev-planner|addyosmani/agent-skills"
  "planning-and-task-breakdown|dev-planner|addyosmani/agent-skills"
  "documentation-and-adrs|dev-planner, executor, reviewer|addyosmani/agent-skills"
  "incremental-implementation|dev-executor|addyosmani/agent-skills"
  "debugging-and-error-recovery|dev-executor|addyosmani/agent-skills"
  "security-and-hardening|dev-reviewer|addyosmani/agent-skills"
  "ponytail|dev-executor|DietrichGebert/ponytail"
  "ponytail-review|dev-reviewer|DietrichGebert/ponytail"
  "security-audit|dev-reviewer|cloudflare/security-audit-skill"
)

find_skill() {
  local name="$1"
  shift
  for root in "$@"; do
    if [[ -f "$root/$name/SKILL.md" ]]; then
      echo "$root/$name/SKILL.md"
      return 0
    fi
  done
  return 1
}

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
  echo "=== Antigravity Dependency Check ==="
  AGY_BASE="$HOME/.gemini/config"
  AGY_PLUGIN="$AGY_BASE/plugins/dev-workflow"

  AGY_ROOTS=("$AGY_BASE/skills" "$HOME/.agents/skills")
  if [[ -d "$AGY_BASE/plugins" ]]; then
    for d in "$AGY_BASE/plugins"/*; do
      [[ -d "$d/skills" ]] && AGY_ROOTS+=("$d/skills")
    done
  fi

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
  echo "[Required Third-Party Skills]"
  for entry in "${REQUIRED_DEPS[@]}"; do
    IFS='|' read -r name used_by source <<< "$entry"
    if find_skill "$name" "${AGY_ROOTS[@]}" >/dev/null; then
      printf "  [OK]      %-30s (%s)\n" "$name" "$used_by"
    else
      printf "  [MISSING] %-30s (%s) <- https://github.com/%s\n" "$name" "$used_by" "$source"
      OVERALL_MISSING=$((OVERALL_MISSING + 1))
    fi
  done

  if [[ -f "$AGY_BASE/plugins/antislop/rules/antislop.md" ]]; then
    echo ""
    echo "  [NOTE]    antislop plugin detected at ~/.gemini/config/plugins/antislop."
    echo "            Keep it disabled in Antigravity Customizations so its always-on rule does not interrupt /dev-workflow."
  fi
fi

if [[ "$TARGET" == "all" || "$TARGET" == "claude" ]]; then
  echo ""
  echo "=== Claude Code Dependency Check ==="
  CC_BASE="$HOME/.claude"
  CC_ROOTS=("$CC_BASE/skills" "$HOME/.agents/skills")

  echo ""
  echo "[Core Bundle]"
  check_file "skill:  dev-workflow" "$CC_BASE/skills/dev-workflow/SKILL.md"
  check_file "skill:  dev-git"      "$CC_BASE/skills/dev-git/SKILL.md"
  check_file "skill:  roadmap-builder" "$CC_BASE/skills/roadmap-builder/SKILL.md"
  check_file "agent:  dev-planner"  "$CC_BASE/agents/dev-planner.md"
  check_file "agent:  dev-executor" "$CC_BASE/agents/dev-executor.md"
  check_file "agent:  dev-reviewer" "$CC_BASE/agents/dev-reviewer.md"

  echo ""
  echo "[Required Third-Party Skills]"
  for entry in "${REQUIRED_DEPS[@]}"; do
    IFS='|' read -r name used_by source <<< "$entry"
    if find_skill "$name" "${CC_ROOTS[@]}" >/dev/null; then
      printf "  [OK]      %-30s (%s)\n" "$name" "$used_by"
    else
      printf "  [MISSING] %-30s (%s) <- https://github.com/%s\n" "$name" "$used_by" "$source"
      OVERALL_MISSING=$((OVERALL_MISSING + 1))
    fi
  done
fi

echo ""
if [[ "$OVERALL_MISSING" -eq 0 ]]; then
  echo "ALL CHECKS PASSED: dev-workflow and all 10 required third-party skills are ready."
  exit 0
else
  echo "MISSING ITEMS DETECTED: $OVERALL_MISSING item(s) missing. See output above."
  exit 1
fi
