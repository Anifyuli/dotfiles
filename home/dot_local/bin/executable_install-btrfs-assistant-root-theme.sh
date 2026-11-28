#!/usr/bin/env bash
# Install root-owned Qt6 theme files used by the BTRFS Assistant launcher.
# Run once after chezmoi apply: sudo ~/.local/bin/install-btrfs-assistant-root-theme.sh
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo or pkexec: $0" >&2
  exit 1
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
data_dir="$script_dir/../share/btrfs-assistant-root"
[[ -d "$data_dir" ]] || { echo "Missing theme data: $data_dir" >&2; exit 1; }

install -d -m 0755 /etc/btrfs-assistant-qt6/color-schemes
install -d -m 0755 /etc/btrfs-assistant-qt6/light/qt6ct
install -d -m 0755 /etc/btrfs-assistant-qt6/dark/qt6ct

install -o root -g root -m 0644 \
  "$data_dir/color-schemes/GruvboxMaterialBlueLight.colors" \
  /etc/btrfs-assistant-qt6/color-schemes/GruvboxMaterialBlueLight.colors
install -o root -g root -m 0644 \
  "$data_dir/color-schemes/GruvboxMaterialBlueDark.colors" \
  /etc/btrfs-assistant-qt6/color-schemes/GruvboxMaterialBlueDark.colors
install -o root -g root -m 0644 \
  "$data_dir/qt6ct-light.conf" /etc/btrfs-assistant-qt6/light/qt6ct/qt6ct.conf
install -o root -g root -m 0644 \
  "$data_dir/qt6ct-dark.conf" /etc/btrfs-assistant-qt6/dark/qt6ct/qt6ct.conf

# Papirus Gruvbox overlays must be system-wide; root must not read user icons.
if [[ -n ${SUDO_USER:-} && ${SUDO_USER} != root ]]; then
  invoking_home=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
  invoking_home="${HOME:-/root}"
fi
generator="${CHEZMOI_HOME:-$invoking_home/.local/share/chezmoi/home}/.chezmoiscripts/run_after_papirus-gruvbox.sh"
if [[ -f "$generator" ]]; then
  PAPIRUS_GRUVBOX_ICON_ROOT=/usr/share/icons bash "$generator"
else
  echo "Warning: Papirus generator not found at $generator; icon themes not installed." >&2
fi

echo "Installed root-owned BTRFS Assistant Qt6 theme in /etc/btrfs-assistant-qt6."
