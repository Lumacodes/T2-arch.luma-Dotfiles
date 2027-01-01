#!/usr/bin/env bash
# Clean minimalist Touch Bar tweaks for MacBookPro16,1 (tiny-dfr).
# - Hides boxy button outlines (ShowButtonOutlines = false)
# - Double-tap Fn (200ms) toggles Media <-> F1-F12 layer (DoublePressSwitchLayers = 200)
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run as root: sudo bash $0"
    exit 1
fi

CFG="/etc/tiny-dfr/config.toml"
cp -a "$CFG" "${CFG}.bak-$(date +%Y%m%d-%H%M%S)"
sed -i 's/^ShowButtonOutlines = .*/ShowButtonOutlines = false/' "$CFG"
sed -i 's/^DoublePressSwitchLayers = .*/DoublePressSwitchLayers = 200/' "$CFG"
systemctl restart tiny-dfr.service
grep -E "^(ShowButtonOutlines|DoublePressSwitchLayers|MediaLayerDefault|AdaptiveBrightness)" "$CFG"
