#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Run as root: sudo bash $0"
    exit 1
fi

mkdir -p /etc/udev/rules.d /etc/modules-load.d /etc/tmpfiles.d
printf 'KERNEL=="uinput", SUBSYSTEM=="misc", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"\n' > /etc/udev/rules.d/99-uinput.rules
printf 'uinput\n' > /etc/modules-load.d/uinput.conf
printf 'z /dev/uinput 0660 root input -\n' > /etc/tmpfiles.d/uinput.conf

modprobe uinput
udevadm control --reload-rules
udevadm trigger --action=add --sysname-match=uinput || true
chgrp input /dev/uinput
chmod 0660 /dev/uinput
ls -la /dev/uinput
