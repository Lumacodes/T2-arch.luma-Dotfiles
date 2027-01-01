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
