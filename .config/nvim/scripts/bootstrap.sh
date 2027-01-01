#!/usr/bin/env sh
set -eu

echo "==> Checking Neovim version..."
if ! command -v nvim >/dev/null 2>&1; then
  echo "Error: neovim (>= 0.12) not found on PATH." >&2
  exit 1
fi
nvim --version | head -n 1

echo "==> Installing agentic skills into detected skill directories..."
ROOT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
if [ -f "$ROOT_DIR/skills/nexus/SKILL.md" ]; then
  for base in "$HOME/.gemini/config/skills" "$HOME/.claude/skills" "$HOME/.agents/skills"; do
    parent=$(dirname "$base")
    if [ -d "$parent" ]; then
      mkdir -p "$base/nexus"
      cp "$ROOT_DIR/skills/nexus/SKILL.md" "$base/nexus/SKILL.md"
      echo "Installed nexus skill -> $base/nexus/SKILL.md"
    fi
  done
fi

echo "==> Installing RTK (Rust Token Killer) if missing..."
if ! command -v rtk >/dev/null 2>&1; then
  curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh
fi

echo "==> Syncing Neovim plugins via vim.pack..."
nvim --headless "+qa"

echo "==> Done. Open 'nvim' to launch."
