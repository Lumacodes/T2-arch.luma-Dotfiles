#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Please run as root: sudo bash $0"
    exit 1
fi

BACKUP_DIR="/root/arch-opt-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$BACKUP_DIR"

backup() {
    local f="$1"
    if [[ -f "$f" ]]; then
        mkdir -p "$BACKUP_DIR$(dirname "$f")"
        cp -a "$f" "$BACKUP_DIR$f"
    fi
}

echo "==> Backing up modified configs to $BACKUP_DIR"

# 1. Deduplicate /etc/fstab (currently duplicated 4x -> breaks systemd-fstab-generator)
echo "==> Deduplicating /etc/fstab"
backup /etc/fstab
python3 - <<'PY'
from pathlib import Path

p = Path("/etc/fstab")
lines = p.read_text().splitlines()
seen_entries = set()
out = []
pending_comment = []

for line in lines:
    s = line.strip()
    if not s:
        if out and out[-1] != "":
            out.append("")
        pending_comment.clear()
    elif s.startswith("#"):
        # Keep header comments before any real mount entry; buffer per-entry device comments
        if not seen_entries and not s.startswith("# /dev/"):
            out.append(line)
        else:
            pending_comment.append(line)
    else:
        key = " ".join(s.split())
        if key not in seen_entries:
            seen_entries.add(key)
            if out and out[-1] != "":
                out.append("")
            out.extend(pending_comment)
            out.append(line)
        pending_comment.clear()

p.write_text("\n".join(out).rstrip() + "\n")
PY
findmnt --verify --verbose || true

# 2. Early KMS in mkinitcpio (fixes black screen race on amdgpu/i915 + faster boot)
echo "==> Configuring early KMS (amdgpu i915) and fast zstd in /etc/mkinitcpio.conf"
backup /etc/mkinitcpio.conf
sed -i 's/^MODULES=().*/MODULES=(amdgpu i915)/' /etc/mkinitcpio.conf
sed -i 's/^#COMPRESSION="zstd"/COMPRESSION="zstd"/' /etc/mkinitcpio.conf
sed -i 's/^#COMPRESSION_OPTIONS=()/COMPRESSION_OPTIONS=(-T0 -1)/' /etc/mkinitcpio.conf

# 3. Ensure greetd waits for internal panel DRM node (eDP-1) before launching dms-greeter/niri
echo "==> Adding eDP-1 DRM readiness wait to greetd.service"
mkdir -p /etc/systemd/system/greetd.service.d
backup /etc/systemd/system/greetd.service.d/override.conf
cat > /etc/systemd/system/greetd.service.d/override.conf <<'EOF'
[Unit]
After=systemd-user-sessions.service plymouth-quit.service plymouth-quit-wait.service
Conflicts=getty@tty2.service

[Service]
Environment=LIBSEAT_BACKEND=logind
ExecStartPre=/bin/sh -c 'for i in $(seq 1 50); do ls /sys/class/drm/card*-eDP-1 >/dev/null 2>&1 && exit 0; sleep 0.1; done; exit 0'
EOF

# 4. Sync dms-greeter config/group permissions for luma
echo "==> Repairing dms-greeter sync and permissions"
if command -v dms-greeter >/dev/null 2>&1; then
    dms-greeter sync || echo "    [note] If dms-greeter sync needs user context, run: sudo -u luma dms-greeter sync"
fi

# 5. Fix t2fanrd first-boot race waiting for macsmc-hwmon
echo "==> Adding hwmon readiness wait to t2fanrd.service"
mkdir -p /etc/systemd/system/t2fanrd.service.d
cat > /etc/systemd/system/t2fanrd.service.d/wait-hwmon.conf <<'EOF'
[Service]
ExecStartPre=/bin/sh -c 'for i in $(seq 1 40); do ls /sys/devices/pci0000:00/0000:00:1f.0/APP0001:00/macsmc-hwmon/hwmon/hwmon*/fan1_target >/dev/null 2>&1 && exit 0; sleep 0.25; done; exit 0'
EOF

# 6. NVMe I/O scheduler = none (lowest latency / highest IOPS on Apple ANS2 NVMe)
echo "==> Setting NVMe scheduler to 'none'"
cat > /etc/udev/rules.d/60-nvme-scheduler.rules <<'EOF'
ACTION=="add|change", KERNEL=="nvme[0-9]n[0-9]", ATTR{queue/scheduler}="none"
EOF
if [[ -w /sys/block/nvme0n1/queue/scheduler ]]; then
    echo none > /sys/block/nvme0n1/queue/scheduler || true
fi

# 7. Network & kernel performance tuning (BBR + CAKE + dirty writeback + low-latency)
echo "==> Enabling BBR + CAKE modules and applying /etc/sysctl.d/99-psycho.conf"
cat > /etc/modules-load.d/99-net-opt.conf <<'EOF'
tcp_bbr
sch_cake
EOF
modprobe tcp_bbr 2>/dev/null || true
modprobe sch_cake 2>/dev/null || true

cat > /etc/sysctl.d/99-psycho.conf <<'EOF'
# Writeback tuning for NVMe + Btrfs (prevents I/O stalls)
vm.dirty_background_bytes = 67108864
vm.dirty_bytes = 268435456

# Reduce overhead & micro-stutter
kernel.nmi_watchdog = 0
kernel.split_lock_mitigate = 0

# Better throughput and lower latency under load
net.core.default_qdisc = cake
net.ipv4.tcp_congestion_control = bbr
net.core.netdev_max_backlog = 16384
net.ipv4.tcp_fastopen = 3

# Dev/watcher headroom
fs.inotify.max_user_watches = 524288
EOF
sysctl --system >/dev/null

# 8. Journald size cap
echo "==> Capping systemd journald to 200M"
mkdir -p /etc/systemd/journald.conf.d
cat > /etc/systemd/journald.conf.d/99-limit.conf <<'EOF'
[Journal]
SystemMaxUse=200M
EOF

# 9. Boot speed: disable NetworkManager-wait-online
echo "==> Disabling NetworkManager-wait-online.service"
systemctl disable NetworkManager-wait-online.service 2>/dev/null || true

# 10. Pacman & makepkg turbo
echo "==> Optimizing pacman.conf and makepkg.conf"
backup /etc/pacman.conf
sed -i 's/^#Color/Color/' /etc/pacman.conf
grep -q '^ILoveCandy' /etc/pacman.conf || sed -i '/^Color$/a ILoveCandy' /etc/pacman.conf
sed -i 's/^#VerbosePkgLists/VerbosePkgLists/' /etc/pacman.conf
sed -i 's/^ParallelDownloads = .*/ParallelDownloads = 10/' /etc/pacman.conf

backup /etc/makepkg.conf
sed -i 's/-march=x86-64 -mtune=generic/-march=native -mtune=native/' /etc/makepkg.conf
sed -i "s/^#MAKEFLAGS=.*/MAKEFLAGS=\"-j$(nproc)\"/" /etc/makepkg.conf

# 11. Clean duplicate 'quiet' and shorten GRUB timeout
echo "==> Cleaning /etc/default/grub (dedup 'quiet', timeout=1s)"
backup /etc/default/grub
sed -i 's/^GRUB_TIMEOUT=.*/GRUB_TIMEOUT=1/' /etc/default/grub
sed -i 's/^GRUB_CMDLINE_LINUX="quiet /GRUB_CMDLINE_LINUX="/' /etc/default/grub

# Optional interactive items
echo ""
read -r -p "Disable broken kait2en-t2-touchid.service (crash-looping, missing config)? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    systemctl disable --now kait2en-t2-touchid.service 2>/dev/null || true
    backup /etc/pam.d/system-local-login
    sed -i 's/^\(auth[[:space:]]\+sufficient[[:space:]]\+pam_fprintd\.so.*\)$/# \1/' /etc/pam.d/system-local-login
    echo "    Disabled kait2en-t2-touchid.service and commented pam_fprintd in system-local-login"
fi

read -r -p "Disable tiny-dfr.service (causing 90s boot timeout waiting for /dev/tiny_dfr_display)? [y/N] " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
    systemctl disable --now tiny-dfr.service 2>/dev/null || true
    echo "    Disabled tiny-dfr.service"
fi

read -r -p "Add mitigations=off to kernel cmdline? (Big i7-9750H perf boost, REDUCES CPU security!) [y/N] " ans
if [[ "${ans:-N}" =~ ^[Yy]$ ]]; then
    if ! grep -q 'mitigations=off' /etc/default/grub; then
        sed -i 's/^GRUB_CMDLINE_LINUX_DEFAULT="\([^"]*\)"/GRUB_CMDLINE_LINUX_DEFAULT="\1 mitigations=off"/' /etc/default/grub
    fi
    echo "    Added mitigations=off to GRUB_CMDLINE_LINUX_DEFAULT"
fi

read -r -p "Clean /boot/efi dirty FAT32 flag with fsck.vfat -a? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    if mountpoint -q /boot/efi; then
        if umount /boot/efi; then
            fsck.vfat -a /dev/nvme0n1p3 || true
            mount /boot/efi
        else
            echo "    [skip] /boot/efi is busy; run fsck.vfat -a /dev/nvme0n1p3 later when unmounted"
        fi
    fi
fi

read -r -p "Clean pacman package cache (keep last 2 versions)? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    paccache -rk2 || true
fi

# 12. Rebuild initramfs, GRUB config, and reload systemd
echo "==> Rebuilding initramfs (mkinitcpio -P)"
mkinitcpio -P

echo "==> Regenerating /boot/grub/grub.cfg"
grub-mkconfig -o /boot/grub/grub.cfg

echo "==> Reloading systemd daemon and restarting journald"
systemctl daemon-reload
systemctl restart systemd-journald

echo ""
echo "DONE! Reboot to apply early KMS, clean fstab, NVMe/kernel tuning, and instant greeter."
echo "Backups saved at: $BACKUP_DIR"
