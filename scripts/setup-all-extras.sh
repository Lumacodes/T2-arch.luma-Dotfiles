#!/usr/bin/env bash
# Install extra Sway/TUI utilities and enable T2 Touch ID (fprintd + PAM).
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run as root: sudo bash $0"
    exit 1
fi

TARGET_USER="${SUDO_USER:-luma}"

echo "==> 1. Installing wl-clip-persist, yazi, btop..."
pacman -S --needed --noconfirm wl-clip-persist yazi btop

echo "==> 2. Configuring KaiT2en Touch ID (/etc/kait2en/t2-touchid.conf)..."
mkdir -p /etc/kait2en
if [[ -f /usr/share/kait2en/t2-touchid.conf ]]; then
    sed "s/^T2_TOUCHID_BIND_USER=.*/T2_TOUCHID_BIND_USER=${TARGET_USER}/" \
        /usr/share/kait2en/t2-touchid.conf > /etc/kait2en/t2-touchid.conf
else
    cat > /etc/kait2en/t2-touchid.conf <<EOF
T2_TOUCHID_UID=auto
T2_TOUCHID_FLAGS=0
T2_TOUCHID_BIND_USER=${TARGET_USER}
T2_TOUCHID_SOCKET=/run/t2-touchid/fprint.sock
EOF
fi

echo "==> 3. Enabling Touch ID in PAM (/etc/pam.d/sudo & /etc/pam.d/swaylock)..."
add_pam_fprintd() {
    local file="$1"
    [[ -f "$file" ]] || return 0
    if ! grep -q "pam_fprintd.so" "$file"; then
        cp -a "$file" "${file}.bak-$(date +%Y%m%d-%H%M%S)"
        python3 - "$file" <<'PY'
from pathlib import Path
import sys
p = Path(sys.argv[1])
lines = p.read_text().splitlines(keepends=True)
out = []
inserted = False
for line in lines:
    if not inserted and not line.startswith("#"):
        out.append("auth\t\tsufficient\tpam_fprintd.so\n")
        inserted = True
    out.append(line)
if not inserted:
    out.append("auth\t\tsufficient\tpam_fprintd.so\n")
p.write_text("".join(out))
PY
    fi
}
add_pam_fprintd /etc/pam.d/sudo
add_pam_fprintd /etc/pam.d/swaylock

echo "==> 4. Starting t2-touchid & fprintd services..."
systemctl reset-failed t2-touchid-network-setup.service kait2en-t2-touchid.service fprintd.service 2>/dev/null || true
systemctl enable --now t2-touchid-network-setup.service kait2en-t2-touchid.service
systemctl restart fprintd.service || true

echo "==> Touch ID status:"
systemctl is-active kait2en-t2-touchid.service fprintd.service || true
fprintd-list "$TARGET_USER" || true
