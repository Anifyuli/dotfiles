#!/usr/bin/env bash
set -euo pipefail

if [[ ${EUID:-} -ne 0 ]]; then
    echo "Run with sudo: sudo $0" >&2
    exit 1
fi

src="$(cd -- "$(dirname -- "$0")" && pwd)"
owner=anifyuli
group="$(id -gn "$owner")"

install -Dm0755 "$src/helper.py" /usr/local/libexec/dms-battery-threshold
install -Dm0755 "$src/apply.sh" /usr/local/bin/dms-battery-threshold-apply
install -d -o "$owner" -g "$group" "/home/$owner/.local/bin"
install -o "$owner" -g "$group" -m0755 "$src/pkexec-shim.sh" "/home/$owner/.local/bin/pkexec"
install -Dm0644 "$src/policy.xml" /usr/share/polkit-1/actions/dev.duxlabs.dms.battery-threshold.policy
install -Dm0644 "$src/rules.js" /etc/polkit-1/rules.d/49-dms-battery-threshold.rules
install -Dm0644 "$src/service.conf" /etc/systemd/system/dms-battery-threshold.service

systemctl daemon-reload
systemctl enable --now dms-battery-threshold.service
systemctl try-restart polkit.service

echo "Installed. Runtime apply: dms-battery-threshold-apply"
