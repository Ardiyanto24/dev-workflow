#!/usr/bin/env bash
# Installs self-contained dev-workflow v3.0 for Antigravity and/or Claude Code
# on macOS/Linux, then runs check-deps.sh to verify the installed bundle.
# Usage: ./scripts/install.sh [all|antigravity|claude]

set -euo pipefail

TARGET="${1:-all}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

if [[ "$TARGET" == "all" || "$TARGET" == "antigravity" ]]; then
  AGY_DST="$HOME/.gemini/config/plugins/dev-workflow"
  echo "Installing Antigravity plugin -> $AGY_DST"
  rm -rf "$AGY_DST/agents" "$AGY_DST/skills"
  mkdir -p "$AGY_DST"
  cp "$REPO_ROOT/plugin.json" "$REPO_ROOT/README.md" "$AGY_DST/"
  cp -R "$REPO_ROOT/agents" "$AGY_DST/"
  cp -R "$REPO_ROOT/skills" "$AGY_DST/"
  echo "  [OK] Antigravity plugin synced."
fi

if [[ "$TARGET" == "all" || "$TARGET" == "claude" ]]; then
  CC_SRC="$REPO_ROOT/claude-code"
  CC_HOME="$HOME/.claude"
  echo "Installing Claude Code agents & skills -> $CC_HOME"
  mkdir -p "$CC_HOME/agents" "$CC_HOME/skills/dev-workflow/references" "$CC_HOME/skills/dev-git" "$CC_HOME/skills/roadmap-builder"
  cp "$CC_SRC/agents"/dev-*.md "$CC_HOME/agents/"
  cp "$CC_SRC/skills/dev-workflow/SKILL.md" "$CC_HOME/skills/dev-workflow/"
  cp "$CC_SRC/skills/dev-workflow/references"/* "$CC_HOME/skills/dev-workflow/references/"
  cp "$CC_SRC/skills/dev-git/SKILL.md" "$CC_HOME/skills/dev-git/"
  cp "$CC_SRC/skills/roadmap-builder/SKILL.md" "$CC_HOME/skills/roadmap-builder/"
  echo "  [OK] Claude Code agents & skills synced."
fi

bash "$SCRIPT_DIR/check-deps.sh" "$TARGET"
