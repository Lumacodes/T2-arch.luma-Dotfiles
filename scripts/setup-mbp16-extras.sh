#!/usr/bin/env bash
set -euo pipefail

# Extra MBP16,1 (T2) optimizations inspired by community GitHub projects:
#   - ngodn/linux-t2-mbp16_1-arch-audio-setup (6-speaker PipeWire DSP + mic beamforming)
#   - ActionRetro/t2-power-tweaks (Thunderbolt idle power + keyboard backlight wake fix)
# Explicitly DOES NOT touch battery charge_control_end_threshold.

if [[ $EUID -eq 0 ]]; then
    echo "Run this as your normal user (it uses sudo only when needed): bash $0"
    exit 1
fi

echo "==> MBP16,1 Extras Installer (charge limits untouched)"
echo ""

# 1. Thunderbolt idle power saving (ActionRetro/t2-power-tweaks)
#    USB-C charging, hubs, and DisplayPort Alt-Mode continue working normally.
#    Only Thunderbolt 3 docks/eGPUs need: sudo modprobe thunderbolt
read -r -p "1) Blacklist thunderbolt module to cut idle TB rail power & speed up S3 wake? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    echo "==> Writing /etc/modprobe.d/99-thunderbolt-power.conf"
    sudo tee /etc/modprobe.d/99-thunderbolt-power.conf >/dev/null <<'EOF'
# Save idle power & speed up S3 resume on T2 Macs (USB-C still works normally).
# Re-enable on demand for TB3 docks/eGPUs with: sudo modprobe thunderbolt
blacklist thunderbolt
EOF
    echo "    Done (takes full effect after reboot; test now with: sudo modprobe -r thunderbolt)"
fi

echo ""

# 2. Keyboard backlight wake fix (ActionRetro/t2-power-tweaks)
read -r -p "2) Install post-resume keyboard backlight fix (restarts upower after S3 wake)? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    echo "==> Installing /usr/lib/systemd/system-sleep/t2-kbd-backlight"
    sudo tee /usr/lib/systemd/system-sleep/t2-kbd-backlight >/dev/null <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == "post" ]]; then
    sleep 2
    systemctl try-restart upower.service || true
fi
EOF
    sudo chmod 755 /usr/lib/systemd/system-sleep/t2-kbd-backlight
    echo "    Done"
fi

echo ""

# 3. 6-Speaker PipeWire DSP + speaker protection (ngodn/linux-t2-mbp16_1-arch-audio-setup)
read -r -p "3) Install MBP16,1 6-speaker PipeWire DSP + mic beamforming? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    echo "==> Installing lsp-plugins-lv2 via pacman"
    sudo pacman -S --needed lsp-plugins-lv2 git

    echo "==> Installing AUR LV2 plugins (bankstown, triforce) via yay"
    yay -S --needed bankstown triforce

    REPO_DIR="$HOME/builds/linux-t2-mbp16_1-arch-audio-setup"
    mkdir -p "$HOME/builds"
    if [[ -d "$REPO_DIR/.git" ]]; then
        git -C "$REPO_DIR" pull --ff-only
    else
        git clone https://github.com/ngodn/linux-t2-mbp16_1-arch-audio-setup.git "$REPO_DIR"
    fi

    echo "==> Cloned to: $REPO_DIR"
    ls -la "$REPO_DIR"
    read -r -p "    Run $REPO_DIR/install.sh now? (Tip: choose option 3 for speakers + mic) [Y/n] " run_it
    if [[ "${run_it:-Y}" =~ ^[Yy]$ ]]; then
        chmod +x "$REPO_DIR/install.sh"
        (cd "$REPO_DIR" && ./install.sh)
        systemctl --user restart pipewire pipewire-pulse wireplumber
        echo "    PipeWire restarted with MBP16,1 DSP!"
    else
        echo "    Skipped running install.sh. Inspect and run it anytime inside: $REPO_DIR"
    fi
fi

echo ""
echo "ALL DONE! Battery charge_control_end_threshold was NOT modified ($(cat /sys/class/power_supply/macsmc-battery/charge_control_end_threshold 2>/dev/null || echo n/a))."
