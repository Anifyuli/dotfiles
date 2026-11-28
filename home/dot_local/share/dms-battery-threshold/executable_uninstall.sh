#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID:-} -ne 0 ]]; then
    echo "Run with sudo: sudo $0" >&2
    exit 1
fi

systemctl disable --now dms-battery-threshold.service >/dev/null 2>&1 || true

rm -f /usr/local/libexec/dms-battery-threshold
rm -f /usr/local/bin/dms-battery-threshold-apply
rm -f /home/anifyuli/.local/bin/pkexec
rm -f /usr/share/polkit-1/actions/dev.duxlabs.dms.battery-threshold.policy
rm -f /etc/polkit-1/rules.d/49-dms-battery-threshold.rules
rm -f /etc/systemd/system/dms-battery-threshold.service

systemctl daemon-reload
systemctl try-restart polkit.service >/dev/null 2>&1 || true

echo "Uninstalled dms-battery-threshold module"
