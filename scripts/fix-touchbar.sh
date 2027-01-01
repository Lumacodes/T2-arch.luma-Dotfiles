#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo bash $0"
    exit 1
fi

# Helper that resets 05ac:8302 USB config until appletbdrm binds cleanly
cat > /usr/local/bin/fix-touchbar.sh <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

has_appletbdrm_card() {
    for c in /sys/class/drm/card*; do
        [[ -e "$c/device/driver" ]] || continue
        if [[ "$(basename "$(readlink -f "$c/device/driver")")" == "appletbdrm" ]]; then
            return 0
        fi
    done
    return 1
}

find_tb_usb() {
    for d in /sys/bus/usb/devices/*; do
        [[ -f "$d/idVendor" && -f "$d/idProduct" ]] || continue
        if [[ "$(cat "$d/idVendor")" == "05ac" && "$(cat "$d/idProduct")" == "8302" ]]; then
            echo "$d"
            return 0
        fi
    done
    return 1
}

if has_appletbdrm_card; then
    echo "appletbdrm is already bound."
    exit 0
fi

USB_DEV="$(find_tb_usb || true)"
if [[ -z "$USB_DEV" ]]; then
    echo "ERROR: Touch Bar USB device (05ac:8302) not found."
    exit 1
fi

echo "Found Touch Bar Display at: $USB_DEV"
modprobe appletbdrm || true

for attempt in 1 2 3; do
    echo "Resetting USB config (attempt $attempt/3)..."
    echo 0 > "$USB_DEV/bConfigurationValue"
    sleep 1
    echo 2 > "$USB_DEV/bConfigurationValue"

    # Wait up to 3s for appletbdrm to probe and create DRM node
    for _ in $(seq 1 30); do
        if has_appletbdrm_card; then
            echo "SUCCESS: appletbdrm initialized!"
            exit 0
        fi
        sleep 0.1
    done
    sleep 1
done

echo "ERROR: appletbdrm still failed to bind after 3 attempts."
dmesg | grep -i appletbdrm | tail -n 10 || true
exit 1
EOF
chmod +x /usr/local/bin/fix-touchbar.sh

# Run it RIGHT NOW to bring Touch Bar back immediately
echo "==> Fixing Touch Bar right now..."
/usr/local/bin/fix-touchbar.sh

# Ensure tiny-dfr is enabled and running right now
echo "==> Enabling and starting tiny-dfr.service..."
systemctl reset-failed tiny-dfr.service 2>/dev/null || true
systemctl enable tiny-dfr.service
systemctl restart tiny-dfr.service

# Install permanent boot auto-fix service
echo "==> Installing permanent boot auto-fix (touchbar-fix.service)..."
cat > /etc/systemd/system/touchbar-fix.service <<'EOF'
[Unit]
Description=Retry appletbdrm USB init if T2 Touch Bar timed out (-110)
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/fix-touchbar.sh
ExecStartPost=-/usr/bin/systemctl restart tiny-dfr.service

[Install]
WantedBy=multi-user.target
EOF

# Also re-init Touch Bar automatically after suspend/resume
mkdir -p /usr/lib/systemd/system-sleep
cat > /usr/lib/systemd/system-sleep/touchbar-fix <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == "post" ]]; then
    sleep 1
    /usr/local/bin/fix-touchbar.sh && systemctl restart tiny-dfr.service || true
fi
EOF
chmod +x /usr/lib/systemd/system-sleep/touchbar-fix

# Remove the 90s boot hang from tiny-dfr waiting on dev-tiny_dfr_display.device
# (touchbar-fix.service will retry and start it cleanly if boot probe timed out)
mkdir -p /etc/systemd/system/tiny-dfr.service.d
cat > /etc/systemd/system/tiny-dfr.service.d/zzz-no-hang.conf <<'EOF'
[Unit]
BindsTo=
After=
After=systemd-user-sessions.service systemd-logind.service graphical.target
EOF

systemctl daemon-reload
systemctl enable touchbar-fix.service

echo ""
echo "DONE! Touch Bar status:"
systemctl is-active tiny-dfr.service || true
ls -la /sys/class/drm/ | grep -iE "card" || true
