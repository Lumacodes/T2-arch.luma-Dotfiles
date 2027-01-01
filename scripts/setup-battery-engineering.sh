#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run as root: sudo bash $0"
    exit 1
fi

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SYS="$DOTFILES_DIR/system"

install -Dm755 "$SYS/usr/local/bin/sway-session" /usr/local/bin/sway-session
install -Dm755 "$SYS/usr/local/bin/t2-power-tune" /usr/local/bin/t2-power-tune
install -Dm644 "$SYS/etc/udev/rules.d/99-t2-battery.rules" /etc/udev/rules.d/99-t2-battery.rules
install -Dm644 "$SYS/etc/systemd/system/t2-power-tune.service" /etc/systemd/system/t2-power-tune.service
install -Dm644 "$SYS/etc/systemd/logind.conf.d/99-t2-powerkey.conf" /etc/systemd/logind.conf.d/99-t2-powerkey.conf

mkdir -p /usr/lib/systemd/system-sleep
cat > /usr/lib/systemd/system-sleep/t2-power-tune <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == "post" ]]; then
    sleep 1
    /usr/local/bin/t2-power-tune auto || true
fi
EOF
chmod 755 /usr/lib/systemd/system-sleep/t2-power-tune

# Update /usr/share/wayland-sessions/sway.desktop to use /usr/local/bin/sway-session
if [[ -f /usr/share/wayland-sessions/sway.desktop ]]; then
    sed -i 's|^Exec=sway$|Exec=/usr/local/bin/sway-session|' /usr/share/wayland-sessions/sway.desktop
fi

# Grant passwordless t2-power-tune auto to luma alongside t2-thermal-mode
cat > /etc/sudoers.d/t2-thermal-mode <<'EOF'
luma ALL=(root) NOPASSWD: /usr/local/bin/t2-thermal-mode eco, /usr/local/bin/t2-thermal-mode perf, /usr/local/bin/t2-power-tune auto
EOF
chmod 440 /etc/sudoers.d/t2-thermal-mode
visudo -cf /etc/sudoers.d/t2-thermal-mode

udevadm control --reload-rules
systemctl daemon-reload
systemctl enable --now t2-power-tune.service
systemctl kill -s HUP systemd-logind 2>/dev/null || true

echo "Battery engineering & Sway session wrapper installed."
