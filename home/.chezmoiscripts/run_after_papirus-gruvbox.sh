#!/usr/bin/env bash
# Build Gruvbox-colored Papirus icon themes that inherit the installed themes.
# DMS/Niri desktop look exists only on ThinkPad-X280.
set -euo pipefail

if [[ "$(hostname -s)" != "ThinkPad-X280" ]]; then
    exit 0
fi

sizes=(16 22 24 32 48 64 96)
icon_root="${PAPIRUS_GRUVBOX_ICON_ROOT:-$HOME/.local/share/icons}"

# Papirus teal SVGs use these three shades; map them to Gruvbox Material blue.
declare -A shade=(
  [dark_0]=#1b1b1b [dark_1]=#355a58 [dark_2]=#7daea3
  [light_0]=#f2e5bc [light_1]=#45707a [light_2]=#7daea3
)

for mode in dark light; do
  parent="Papirus-${mode^}"
  source_dir="/usr/share/icons/$parent"
  target_dir="$icon_root/${parent}-Gruvbox"
  [[ -d "$source_dir" ]] || continue

  mkdir -p "$target_dir"
  {
    printf '[Icon Theme]\n'
    printf 'Name=%s-Gruvbox\n' "$parent"
    printf 'Comment=%s with Gruvbox folder colors and a Kitty icon\n' "$parent"
    printf 'Inherits=%s,hicolor\n' "$parent"
    printf 'FollowsColorScheme=true\n'
    dirs=""
    for size in "${sizes[@]}"; do
      dirs+="${dirs:+,}${size}x${size}/places"
    done
    dirs+=",48x48/apps"
    printf 'Directories=%s\n' "$dirs"
    for size in "${sizes[@]}"; do
      printf '\n[%sx%s/places]\nSize=%s\nContext=Places\n' "$size" "$size" "$size"
    done
    printf '\n[48x48/apps]\nSize=48\nContext=Applications\n'
  } > "$target_dir/index.theme"

  mkdir -p "$target_dir/48x48/apps"
  for size in "${sizes[@]}"; do
    mkdir -p "$target_dir/${size}x${size}/places"
    for icon in "$source_dir/48x48/places"/*; do
      name="${icon##*/}"
      case "$name" in
        folder.svg|folder-*.svg|user-*.svg) ;;
        *) continue ;;
      esac

      target="$(readlink -f "$icon" 2>/dev/null || true)"
      [[ "$target" == */folder-blue* || "$target" == */user-blue* ]] || continue

      teal_name="${target##*/}"
      teal_name="${teal_name/blue/teal}"
      teal_icon="$source_dir/48x48/places/$teal_name"
      [[ -f "$teal_icon" ]] || continue

      sed \
        -e "s/#08382e/${shade[${mode}_0]}/g" \
        -e "s/#12806a/${shade[${mode}_1]}/g" \
        -e "s/#16a085/${shade[${mode}_2]}/g" \
        "$teal_icon" > "$target_dir/${size}x${size}/places/$name"
    done
  done

  gtk-update-icon-cache -qf "$target_dir" 2>/dev/null || true
done

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
rm -f "$cache_dir/icon-cache.kcache" "/var/tmp/kdecache-$(id -un)/icon-cache.kcache" 2>/dev/null || true
