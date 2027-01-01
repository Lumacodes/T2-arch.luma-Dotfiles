#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo bash $0"
    exit 1
fi

# Safety check: warn if battery is critically low before initramfs rebuild
BAT_CAP="$(cat /sys/class/power_supply/macsmc-battery/capacity 2>/dev/null || echo 100)"
BAT_STAT="$(cat /sys/class/power_supply/macsmc-battery/status 2>/dev/null || echo Unknown)"
if [[ "$BAT_STAT" == "Discharging" && "$BAT_CAP" -lt 20 ]]; then
    echo "WARNING: Battery is at ${BAT_CAP}% and Discharging!"
    read -r -p "Plug in your charger if possible. Continue anyway? [y/N] " cont
    if [[ ! "${cont:-N}" =~ ^[Yy]$ ]]; then
        echo "Aborted safely. Plug in and re-run: sudo bash $0"
        exit 1
    fi
fi

BACKUP_DIR="/root/thermal-fix-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"
backup() {
    local f="$1"
    if [[ -f "$f" ]]; then
        mkdir -p "$BACKUP_DIR$(dirname "$f")"
        cp -a "$f" "$BACKUP_DIR$f"
    fi
}

echo "==> Backing up modified files to $BACKUP_DIR"

# 1. Switch internal panel to Intel iGPU (cuts ~18-20 W of idle Radeon Pro 5300M heat)
#    Strict load order: apple_gmux -> i915 -> amdgpu (prevents black screen / eDP race)
echo "==> Enabling Intel iGPU primary via /etc/modprobe.d/apple-gmux.conf"
backup /etc/modprobe.d/apple-gmux.conf
cat > /etc/modprobe.d/apple-gmux.conf <<'EOF'
# Force internal display onto Intel UHD 630 so Radeon Pro 5300M doesn't burn ~24W idle
options apple-gmux force_igd=y
softdep i915 pre: apple-gmux
softdep amdgpu pre: i915
EOF

echo "==> Updating /etc/mkinitcpio.conf module order: (apple_gmux i915 amdgpu)"
backup /etc/mkinitcpio.conf
sed -i 's/^MODULES=.*/MODULES=(apple_gmux i915 amdgpu)/' /etc/mkinitcpio.conf

# 2. Force AMDGPU DPM low + runtime PM auto (fixes 1005 MHz / 736 MHz stuck idle clocks)
echo "==> Updating /etc/udev/rules.d/99-amdgpu-pm.rules (DPM low + runtime PM auto)"
backup /etc/udev/rules.d/99-amdgpu-pm.rules
cat > /etc/udev/rules.d/99-amdgpu-pm.rules <<'EOF'
ACTION=="add|change", SUBSYSTEM=="pci", ATTR{vendor}=="0x1002", ATTR{device}=="0x7340", ATTR{power/control}="auto"
ACTION=="add|change", SUBSYSTEM=="drm", DRIVERS=="amdgpu", ATTR{device/power_dpm_force_performance_level}="low"
EOF

# Apply DPM low immediately (drops dGPU idle temp/watts RIGHT NOW without reboot)
for d in /sys/class/drm/card*/device; do
    if [[ -f "$d/vendor" && "$(cat "$d/vendor")" == "0x1002" && -w "$d/power_dpm_force_performance_level" ]]; then
        echo low > "$d/power_dpm_force_performance_level" || true
    fi
done

# 3. Disable phantom eDP-2 output in Niri (amdgpu exposes dummy eDP-2 with No EDID when force_igd=y)
NIRI_CFG="/home/luma/.config/niri/config.kdl"
if [[ -f "$NIRI_CFG" ]]; then
    echo "==> Setting phantom eDP-2 to 'off' in $NIRI_CFG"
    backup "$NIRI_CFG"
    python3 - <<'PY'
from pathlib import Path
import re

p = Path("/home/luma/.config/niri/config.kdl")
text = p.read_text()
new_block = 'output "eDP-2" {\n    off\n}'
patched, n = re.subn(r'output\s+"eDP-2"\s*\{[^}]*\}', new_block, text, count=1)
if n:
    p.write_text(patched)
    print("    Updated eDP-2 block to off")
else:
    print("    [note] No eDP-2 block found to update")
PY
    chown luma:luma "$NIRI_CFG"
fi

# 4. Tune t2fanrd (/etc/t2fand.conf) — linear curve 50C -> 78C (prevents silent heat soak & BD PROCHOT)
echo "==> Writing /etc/t2fand.conf (linear 50C -> 78C)"
backup /etc/t2fand.conf
cat > /etc/t2fand.conf <<'EOF'
[Fan1]
low_temp = 50
high_temp = 78
speed_curve = linear
always_full_speed = false

[Fan2]
low_temp = 50
high_temp = 78
speed_curve = linear
always_full_speed = false
EOF
systemctl restart t2fanrd.service
sleep 1
echo "    t2fanrd status: $(systemctl is-active t2fanrd.service)"
journalctl -u t2fanrd.service -n 8 --no-pager || true

# 5. Load intel_rapl_msr early (fixes thermald 'NO RAPL sysfs present' race)
echo "==> Loading intel_rapl_msr early via /etc/modules-load.d/99-rapl.conf"
echo "intel_rapl_msr" > /etc/modules-load.d/99-rapl.conf
modprobe intel_rapl_msr 2>/dev/null || true

# 6. Cap Intel i7-9750H RAPL power limits (was 100W PL1 / 125W PL2 -> now 35W PL1 / 60W PL2)
#    Keeps full snappy turbo bursts while stopping sustained heat saturation of the shared heatpipe
echo "==> Creating /usr/local/bin/set-rapl-limits.sh and rapl-limit.service (PL1=35W, PL2=60W)"
cat > /usr/local/bin/set-rapl-limits.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
RAPL="/sys/class/powercap/intel-rapl:0"
if [[ -w "$RAPL/constraint_0_power_limit_uw" ]]; then
    echo 35000000 > "$RAPL/constraint_0_power_limit_uw"
fi
if [[ -w "$RAPL/constraint_1_power_limit_uw" ]]; then
    echo 60000000 > "$RAPL/constraint_1_power_limit_uw"
fi
EOF
chmod +x /usr/local/bin/set-rapl-limits.sh
/usr/local/bin/set-rapl-limits.sh

cat > /etc/systemd/system/rapl-limit.service <<'EOF'
[Unit]
Description=Cap Intel i7-9750H RAPL limits for MBP16,1 thermals (PL1=35W, PL2=60W)
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/set-rapl-limits.sh
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

# Re-apply RAPL limits after S3 suspend/resume (BIOS resets them on wake)
mkdir -p /usr/lib/systemd/system-sleep
cat > /usr/lib/systemd/system-sleep/rapl-limit <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == "post" ]]; then
    sleep 1
    /usr/local/bin/set-rapl-limits.sh || true
fi
EOF
chmod +x /usr/lib/systemd/system-sleep/rapl-limit

systemctl daemon-reload
systemctl enable rapl-limit.service

# 6b. Install passwordless helper for 1-click DMS top bar ECO/PERF toggle
echo "==> Installing /usr/local/bin/t2-thermal-mode for passwordless bar toggle"
cat > /usr/local/bin/t2-thermal-mode <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
DEV="/sys/bus/pci/devices/0000:03:00.0"
RAPL="/sys/class/powercap/intel-rapl:0"
case "${1:-}" in
    eco)
        [[ -w "$DEV/power_dpm_force_performance_level" ]] && echo low > "$DEV/power_dpm_force_performance_level"
        [[ -w "$DEV/power/control" ]] && echo auto > "$DEV/power/control"
        [[ -w "$RAPL/constraint_0_power_limit_uw" ]] && echo 35000000 > "$RAPL/constraint_0_power_limit_uw"
        [[ -w "$RAPL/constraint_1_power_limit_uw" ]] && echo 60000000 > "$RAPL/constraint_1_power_limit_uw"
        ;;
    perf)
        [[ -w "$DEV/power_dpm_force_performance_level" ]] && echo high > "$DEV/power_dpm_force_performance_level"
        [[ -w "$DEV/power/control" ]] && echo on > "$DEV/power/control"
        [[ -w "$RAPL/constraint_0_power_limit_uw" ]] && echo 45000000 > "$RAPL/constraint_0_power_limit_uw"
        [[ -w "$RAPL/constraint_1_power_limit_uw" ]] && echo 75000000 > "$RAPL/constraint_1_power_limit_uw"
        ;;
    *)
        echo "Usage: $0 {eco|perf}" >&2
        exit 2
        ;;
esac
EOF
chmod 755 /usr/local/bin/t2-thermal-mode
chown root:root /usr/local/bin/t2-thermal-mode

cat > /etc/sudoers.d/t2-thermal-mode <<'EOF'
luma ALL=(root) NOPASSWD: /usr/local/bin/t2-thermal-mode eco, /usr/local/bin/t2-thermal-mode perf
EOF
chmod 440 /etc/sudoers.d/t2-thermal-mode
visudo -cf /etc/sudoers.d/t2-thermal-mode

# 7. Rebuild initramfs so new (apple_gmux i915 amdgpu) order + force_igd=y take effect
echo "==> Rebuilding initramfs (mkinitcpio -P)"
mkinitcpio -P

echo ""
echo "==> LIVE CHECK AFTER IMMEDIATE FIXES (full ~20W drop completes after reboot to Intel iGPU):"
echo "    RAPL PL1/PL2: $(cat /sys/class/powercap/intel-rapl:0/constraint_0_power_limit_uw) / $(cat /sys/class/powercap/intel-rapl:0/constraint_1_power_limit_uw) uW"
for d in /sys/class/drm/card*/device/power_dpm_force_performance_level; do
    [[ -f "$d" ]] && echo "    AMDGPU DPM: $(cat "$d")"
done
grep . /sys/class/hwmon/hwmon5/fan*_input /sys/class/hwmon/hwmon6/temp1_input 2>/dev/null || true
echo ""
echo "DONE! Reboot once plugged in to switch to Intel UHD 630 + cut ~20W of idle heat."
echo "Backups saved at: $BACKUP_DIR"
echo "If you ever want full dGPU speed later: echo auto | sudo tee /sys/class/drm/card*/device/power_dpm_force_performance_level"
