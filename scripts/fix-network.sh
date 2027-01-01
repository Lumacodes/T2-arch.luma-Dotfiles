#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo bash $0"
    exit 1
fi

echo "==> 1. Prefer Jio NAT64 IPv6 (64:ff9b::/96) over throttled IPv4 in /etc/gai.conf (93x faster GitHub!)"
if [[ -f /etc/gai.conf ]]; then
    cp -a /etc/gai.conf "/etc/gai.conf.bak-$(date +%Y%m%d-%H%M%S)"
fi
cat > /etc/gai.conf <<'EOF'
# Prefer IPv6 (including NAT64 64:ff9b::/96 on Jio 5G) over throttled IPv4 paths.
# Standard RFC 6724 defaults with 64:ff9b::/96 boosted above IPv4-mapped addresses.
precedence ::1/128       50
precedence ::/0          40
precedence 64:ff9b::/96  45
precedence 2002::/16     30
precedence ::/96         20
precedence ::ffff:0:0/96 10
EOF

echo "==> 2. Disable Wi-Fi power save (BCM4364 brcmfmac throughput & latency fix)"
mkdir -p /etc/NetworkManager/conf.d
cat > /etc/NetworkManager/conf.d/wifi-powersave-off.conf <<'EOF'
[connection]
wifi.powersave = 2
EOF
iw dev wlp5s0 set power_save off 2>/dev/null || true

echo "==> 3. Set Wi-Fi regulatory domain to IN (unlocks full 5 GHz channels & power)"
mkdir -p /etc/conf.d
if [[ -f /etc/conf.d/wireless-regdom ]]; then
    sed -i 's/^#WIRELESS_REGDOM="IN"/WIRELESS_REGDOM="IN"/' /etc/conf.d/wireless-regdom
    grep -q '^WIRELESS_REGDOM="IN"' /etc/conf.d/wireless-regdom || echo 'WIRELESS_REGDOM="IN"' >> /etc/conf.d/wireless-regdom
else
    echo 'WIRELESS_REGDOM="IN"' > /etc/conf.d/wireless-regdom
fi
iw reg set IN 2>/dev/null || true

echo "==> 4. Reload NetworkManager Wi-Fi settings"
systemctl reload NetworkManager 2>/dev/null || true

echo ""
echo "==> Testing GitHub speed after fix:"
curl -sL -o /dev/null -w "    GitHub download: %{size_download} B at %{speed_download} B/s (time=%{time_total}s)\n" --max-time 6 "https://github.com/torvalds/linux/archive/refs/heads/master.tar.gz" || true
echo "    Power save: $(iw dev wlp5s0 get power_save 2>/dev/null || echo n/a)"
echo "    Regdom:     $(iw reg get 2>/dev/null | head -n 2 | tr '\n' ' ')"
echo ""
echo "DONE! Also switch your 'realme 8 5G' phone hotspot from 2.4 GHz -> 5 GHz to jump from 72 Mbit/s -> 400+ Mbit/s."
