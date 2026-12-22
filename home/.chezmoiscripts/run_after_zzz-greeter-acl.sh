#!/usr/bin/env bash
set -euo pipefail

# Niri + DMS desktop stack exists only on ThinkPad-X280.
if [[ "$(hostname -s)" != "ThinkPad-X280" ]]; then
    exit 0
fi

# Keep the DMS greeter able to read this user's theme and wallpaper state.
#
# greetd runs the greeter as the unprivileged `greeter` user. DMS links the
# greeter cache to files in this user's home, so `greeter` needs read access.
# DMS rewrites some of those files with mode 0600 (which clears the ACL mask),
# and newly selected wallpapers are often 0600 too. Re-apply the minimal ACLs
# after every chezmoi apply.

if ! command -v setfacl >/dev/null 2>&1; then
    echo "greeter-acl: setfacl not installed; skipping" >&2
    exit 0
fi

if ! getent group greeter >/dev/null 2>&1; then
    exit 0
fi

# Parent directories only need traverse (x) so greeter can reach the files.
for dir in \
    "$HOME" \
    "$HOME/.config" \
    "$HOME/.cache" \
    "$HOME/.local" \
    "$HOME/.local/state" \
    "$HOME/Pictures"
do
    [[ -d "$dir" ]] && setfacl -m g:greeter:x "$dir"
done

# Files referenced by the greeter cache symlinks.
for file in \
    "$HOME/.config/dms/settings.json" \
    "$HOME/.local/state/dms/session.json" \
    "$HOME/.cache/dms/dms-colors.json"
do
    [[ -f "$file" ]] && setfacl -m g:greeter:r "$file"
done

# DMS state directories: readable now, and new files inherit the ACL.
for dir in \
    "$HOME/.config/dms" \
    "$HOME/.local/state/dms" \
    "$HOME/.cache/dms"
do
    [[ -d "$dir" ]] || continue
    setfacl -m g:greeter:rX "$dir"
    setfacl -m d:g:greeter:rX "$dir"
done

# DMS references selected wallpapers by absolute path. Make the whole library
# readable by greeter and let newly added wallpapers inherit the ACL.
wallpapers="$HOME/Pictures/Wallpapers"
if [[ -d "$wallpapers" ]]; then
    setfacl -R -m g:greeter:rX "$wallpapers"
    while IFS= read -r dir; do
        setfacl -m d:g:greeter:rX "$dir"
    done < <(find "$wallpapers" -type d -print)
fi
