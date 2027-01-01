#!/usr/bin/env bash
# Install the Obsidian Sage Retina Plymouth boot theme and rebuild initramfs.
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run as root: sudo bash $0"
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_THEME="$SCRIPT_DIR/../system/plymouth/obsidian-sage"
DST_THEME="/usr/share/plymouth/themes/obsidian-sage"

mkdir -p "$DST_THEME"
# Copy fallback dialog/lock icons from spinner if present
if [[ -d /usr/share/plymouth/themes/spinner ]]; then
    for f in bullet.png capslock.png entry.png keyboard.png keymap-render.png lock.png; do
        [[ -f "/usr/share/plymouth/themes/spinner/$f" ]] && cp -a "/usr/share/plymouth/themes/spinner/$f" "$DST_THEME/"
    done
fi

cp -a "$SRC_THEME/"* "$DST_THEME/"
plymouth-set-default-theme -R obsidian-sage
echo "==> Plymouth theme active:"
plymouth-set-default-theme
