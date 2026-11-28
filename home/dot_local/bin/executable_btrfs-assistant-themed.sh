#!/usr/bin/env bash
# Keep BTRFS Assistant's root GUI on the same Qt6 theme as user-launched apps.
# pkexec drops Qt env vars, so re-inject them after privilege escalation.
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

exec pkexec env \
  HOME="$HOME" \
  QT_QPA_PLATFORMTHEME=qt6ct \
  QT_QPA_PLATFORMTHEME_QT6=qt6ct \
  QT_STYLE_OVERRIDE=Fusion \
  /usr/bin/btrfs-assistant "${args[@]}" "$@"
