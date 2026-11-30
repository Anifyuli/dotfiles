#!/usr/bin/env bash
# Follow DMS light/dark mode with the matching palette-driven Kvantum theme.
set -euo pipefail

kvconfig="$HOME/.config/Kvantum/kvantum.kvconfig"
scheme="$HOME/.local/share/color-schemes/DankMatugen.colors"
mode=""

if command -v dms >/dev/null 2>&1; then
  mode="$(dms ipc call theme getMode 2>/dev/null | tail -n1 || true)"
fi

case "$mode" in
  light|dark) ;;
  *)
    # DMS may not be ready yet. Infer from the generated Qt color scheme.
    bg="$(awk -F= '
      /^\[Colors:Window\]/ { in_window=1; next }
      /^\[/ { in_window=0 }
      in_window && /^BackgroundNormal=/ { print $2; exit }
    ' "$scheme" 2>/dev/null || true)"
    IFS=, read -r r g b <<< "$bg"
    if [[ -n "${r:-}" && -n "${g:-}" && -n "${b:-}" ]]; then
      (( (r + g + b) / 3 > 128 )) && mode=light || mode=dark
    fi
    ;;
esac

[[ -n "$mode" ]] || exit 0

case "$mode" in
  light) theme=DmsGnomishLight ;;
  dark)  theme=DmsGnomish ;;
esac

current="$(awk -F= '/^theme=/{ print $2; exit }' "$kvconfig" 2>/dev/null || true)"
[[ "$current" == "$theme" ]] && exit 0

mkdir -p "$(dirname "$kvconfig")"
tmp="$(mktemp "${kvconfig}.XXXXXX")"
printf '[General]\ntheme=%s\n\n' "$theme" > "$tmp"
mv -f "$tmp" "$kvconfig"
