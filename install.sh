#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing dotfiles from $DOTFILES_DIR..."

mkdir -p "$HOME/.config" "$HOME/.local/bin"

# Symlink or copy .config directories and files
for item in "$DOTFILES_DIR/.config/"*; do
    name="$(basename "$item")"
    target="$HOME/.config/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "Backing up existing $target -> $target.bak"
        mv "$target" "$target.bak"
    fi
    ln -sfn "$item" "$target"
    echo "Linked ~/.config/$name"
done

# Symlink .local/bin scripts
for item in "$DOTFILES_DIR/.local/bin/"*; do
    name="$(basename "$item")"
    target="$HOME/.local/bin/$name"
    ln -sfn "$item" "$target"
    chmod +x "$item"
    echo "Linked ~/.local/bin/$name"
done

echo "Done! Reload Niri / DMS / Ghostty to apply."
