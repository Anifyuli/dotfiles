#!/usr/bin/env bash
# Launch BTRFS Assistant with a root-owned Qt6 theme, never the user's qt6ct.
set -euo pipefail

args=()
if [[ -n ${XDG_CURRENT_DESKTOP:-} ]]; then
  args+=(--xdg-desktop="$XDG_CURRENT_DESKTOP")
fi
if [[ -n ${WAYLAND_DISPLAY:-} ]]; then
  args+=(--display="${XDG_RUNTIME_DIR:-}/$WAYLAND_DISPLAY")
  if [[ -n ${QT_QPA_PLATFORM:-} ]]; then
    args+=(--platform="$QT_QPA_PLATFORM")
  fi
else
  args+=(--xdg-runtime="${XDG_RUNTIME_DIR:-}")
fi
args+=(--platformtheme=qt6ct --style-override=Fusion)

# Select one of two static, root-owned configs. Untrusted output falls back to light.
mode=light
if command -v dms >/dev/null 2>&1; then
  case "$(dms ipc call theme getMode 2>/dev/null || true)" in
    dark) mode=dark ;;
    light) mode=light ;;
  esac
fi
config_root="/etc/btrfs-assistant-qt6/$mode"
[[ -f "$config_root/qt6ct/qt6ct.conf" ]] || config_root=/etc/btrfs-assistant-qt6/light

exec pkexec env \
  HOME=/root \
  XDG_CONFIG_HOME="$config_root" \
  QT_QPA_PLATFORMTHEME=qt6ct \
  QT_QPA_PLATFORMTHEME_QT6=qt6ct \
  QT_STYLE_OVERRIDE=Fusion \
  /usr/bin/btrfs-assistant "${args[@]}" "$@"
