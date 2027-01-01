#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing dotfiles from $DOTFILES_DIR..."

mkdir -p "$HOME/.config" "$HOME/.local/bin"

link_with_backup() {
    local src="$1"
    local dst="$2"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        echo "Backing up existing $dst -> $dst.bak"
        mv "$dst" "$dst.bak"
    fi
    mkdir -p "$(dirname "$dst")"
    ln -sfn "$src" "$dst"
    echo "Linked $dst"
}

# 1. Shell configs
for f in .bashrc .bash_profile .inputrc; do
    if [ -f "$DOTFILES_DIR/$f" ]; then
        link_with_backup "$DOTFILES_DIR/$f" "$HOME/$f"
    fi
done

# 2. .config directories and files (handle systemd/user units individually)
for item in "$DOTFILES_DIR/.config/"*; do
    name="$(basename "$item")"
    if [ "$name" = "systemd" ]; then
        for unit in "$item/user/"*.service; do
            [ -f "$unit" ] || continue
            uname="$(basename "$unit")"
            link_with_backup "$unit" "$HOME/.config/systemd/user/$uname"
        done
        continue
    fi
    link_with_backup "$item" "$HOME/.config/$name"
done

# 3. .local/bin scripts
for item in "$DOTFILES_DIR/.local/bin/"*; do
    name="$(basename "$item")"
    chmod +x "$item"
    link_with_backup "$item" "$HOME/.local/bin/$name"
done

# 4. Firefox CSS & user.js (detects active default profile under XDG or legacy ~/.mozilla)
if [ -d "$DOTFILES_DIR/firefox" ]; then
    linked_ff=0
    for base in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
        [ -d "$base" ] || continue
        for prof in "$base"/*.default*; do
            [ -d "$prof" ] || continue
            link_with_backup "$DOTFILES_DIR/firefox/chrome" "$prof/chrome"
            link_with_backup "$DOTFILES_DIR/firefox/user.js" "$prof/user.js"
            linked_ff=1
        done
    done
    if [ "$linked_ff" -eq 0 ]; then
        echo "Note: No Firefox *.default* profile found yet. Launch Firefox once and re-run ./install.sh to apply the Firefox rice."
    fi
fi

echo ""
echo "Done! Next steps:"
echo "  - Enable user services: systemctl --user enable --now xremap.service t2-pinch-overview.service"
echo "  - Reload Niri / DMS / Ghostty / Firefox to apply all changes."
echo "  - See README.md for optional T2 MacBook Pro 16,1 system/ hardware tweaks."
