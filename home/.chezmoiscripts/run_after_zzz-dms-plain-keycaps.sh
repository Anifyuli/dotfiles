#!/usr/bin/env bash
set -euo pipefail

# Niri + DMS desktop stack exists only on ThinkPad-X280.
if [[ "$(hostname -s)" != "ThinkPad-X280" ]]; then
    exit 0
fi

# Build a user-level DMS shell dir with plain-text keycap labels and a
# fullscreen-reveal widget-pill tweak.
# Everything mirrors the installed shell except Common/KeyUtils.js and
# Modules/DBar/DBarBody.qml.

pkg_dir="${DMS_SHELL_PACKAGE_DIR:-/usr/share/quickshell/dms}"
shell_dir="$HOME/.local/share/dms-shell/plain-keys"

if [[ ! -f "$pkg_dir/shell.qml" ]]; then
    echo "DMS shell not found at $pkg_dir; skipping plain keycaps" >&2
    exit 0
fi

mkdir -p "$shell_dir/Common"

while IFS= read -r name; do
    [[ "$name" == "Common" || "$name" == "Modules" ]] && continue
    rm -rf -- "$shell_dir/$name"
    ln -s -- "$pkg_dir/$name" "$shell_dir/$name"
done < <(find "$pkg_dir" -mindepth 1 -maxdepth 1 -printf '%f\n')

while IFS= read -r name; do
    [[ "$name" == "KeyUtils.js" ]] && continue
    rm -rf -- "$shell_dir/Common/$name"
    ln -s -- "$pkg_dir/Common/$name" "$shell_dir/Common/$name"
done < <(find "$pkg_dir/Common" -mindepth 1 -maxdepth 1 -printf '%f\n')

rm -rf -- "$shell_dir/Modules"
mkdir -p "$shell_dir/Modules/DBar"
while IFS= read -r name; do
    [[ "$name" == "DBar" ]] && continue
    rm -rf -- "$shell_dir/Modules/$name"
    ln -s -- "$pkg_dir/Modules/$name" "$shell_dir/Modules/$name"
done < <(find "$pkg_dir/Modules" -mindepth 1 -maxdepth 1 -printf '%f\n')

while IFS= read -r name; do
    [[ "$name" == "DBarBody.qml" ]] && continue
    rm -rf -- "$shell_dir/Modules/DBar/$name"
    ln -s -- "$pkg_dir/Modules/DBar/$name" "$shell_dir/Modules/DBar/$name"
done < <(find "$pkg_dir/Modules/DBar" -mindepth 1 -maxdepth 1 -printf '%f\n')

python3 - "$pkg_dir/Common/KeyUtils.js" "$shell_dir/Common/KeyUtils.js" <<'PY'
import re
import sys

src, dst = sys.argv[1:3]
with open(src, encoding="utf-8") as f:
    text = f.read()

plain = r'''const KEY_GLYPH_MAP = {
    "shift": "Shift",
    "ctrl": "Ctrl",
    "control": "Ctrl",
    "alt": "Alt",
    "super": "Super",
    "meta": "Super",
    "win": "Super",
    "shift_l": "Shift L",
    "shift_r": "Shift R",
    "control_l": "Ctrl L",
    "control_r": "Ctrl R",
    "alt_l": "Alt L",
    "alt_r": "Alt R",
    "super_l": "Super L",
    "super_r": "Super R",
    "return": "Enter",
    "enter": "Enter",
    "tab": "Tab",
    "backspace": "Backspace",
    "space": "Space",
    "escape": "Esc",
    "esc": "Esc",
    "up": "Up",
    "down": "Down",
    "left": "Left",
    "right": "Right",
    "page_up": "PgUp",
    "pageup": "PgUp",
    "page_down": "PgDn",
    "pagedown": "PgDn",
    "home": "Home",
    "end": "End",
    "delete": "Del",
    "del": "Del",
    "insert": "Ins",
    "print": "PrtSc",
    "printscreen": "PrtSc",
    "prtscr": "PrtSc",
    "prtsc": "PrtSc",
    "sysrq": "PrtSc",
    "plus": "+",
    "minus": "-",
    "equal": "=",
    "slash": "/",
    "backslash": "\\",
    "bracketleft": "[",
    "bracketright": "]",
    "semicolon": ";",
    "apostrophe": "'",
    "comma": ",",
    "period": ".",
    "grave": "`",
    "wheelscrolldown": "Wheel Down",
    "wheelscrollup": "Wheel Up",
    "wheelscrollleft": "Wheel Left",
    "wheelscrollright": "Wheel Right",
    "mousescrolldown": "Wheel Down",
    "mousescrollup": "Wheel Up",
    "mouse_down": "Wheel Down",
    "mouse_up": "Wheel Up",
    "mouse_left": "Wheel Left",
    "mouse_right": "Wheel Right",
    "scrolldown": "Wheel Down",
    "scrollup": "Wheel Up",

    // Audio & Volume
    "xf86audioraisevolume": "Vol+",
    "audioraisevolume": "Vol+",
    "xf86audiolowervolume": "Vol-",
    "audiolowervolume": "Vol-",
    "xf86audiomute": "Mute",
    "audiomute": "Mute",
    "xf86audiomicmute": "Mic Mute",
    "audiomicmute": "Mic Mute",

    // Media Playback
    "xf86audioplay": "Play",
    "audioplay": "Play",
    "xf86audiopause": "Pause",
    "audiopause": "Pause",
    "xf86audioplaypause": "Play/Pause",
    "audioplaypause": "Play/Pause",
    "xf86audionext": "Next",
    "audionext": "Next",
    "xf86audioprev": "Prev",
    "audioprev": "Prev",
    "xf86audiostop": "Stop",
    "audiostop": "Stop",
    "xf86audiorecord": "Rec",
    "audiorecord": "Rec",
    "xf86audiomedia": "Media",
    "audiomedia": "Media",

    // Display & Brightness
    "xf86monbrightnessup": "Bright+",
    "monbrightnessup": "Bright+",
    "xf86monbrightnessdown": "Bright-",
    "monbrightnessdown": "Bright-",
    "xf86kbdbrightnessup": "Kbd Bright+",
    "kbdbrightnessup": "Kbd Bright+",
    "xf86kbdbrightnessdown": "Kbd Bright-",
    "kbdbrightnessdown": "Kbd Bright-",

    // Hardware & System
    "xf86calculator": "Calc",
    "xf86search": "Search",
    "xf86mail": "Mail",
    "xf86homepage": "Web",
    "xf86explorer": "Files",
    "xf86poweroff": "Power",
    "xf86sleep": "Sleep",
    "xf86wakeup": "Wake",
    "xf86eject": "Eject",
    "xf86launch0": "Launch 0",
    "xf86launch1": "PrtSc",
    "launch1": "PrtSc"
};'''

new, count = re.subn(
    r"const KEY_GLYPH_MAP = \{.*?\n\};",
    lambda _: plain,
    text,
    count=1,
    flags=re.S,
)
if count != 1:
    raise SystemExit("could not replace KEY_GLYPH_MAP")

with open(dst, "w", encoding="utf-8") as f:
    f.write(new)
PY

rm -rf -- "$shell_dir/Modules/DBar/DBarBody.qml"
python3 - "$pkg_dir/Modules/DBar/DBarBody.qml" "$shell_dir/Modules/DBar/DBarBody.qml" <<'PY'
import sys

src, dst = sys.argv[1:3]
with open(src, encoding="utf-8") as f:
    text = f.read()

def replace_once(label, old, new):
    global text
    if text.count(old) != 1:
        raise SystemExit(f"could not patch {label}")
    text = text.replace(old, new)

replace_once(
    "DBarBody effective config",
    "        readonly property bool ipcReveal: !!SettingsData.barIpcRevealStates[barConfig?.id ?? \"\"]\n",
    """        readonly property bool ipcReveal: !!SettingsData.barIpcRevealStates[barConfig?.id ?? ""]

        // Keep the configured bar background; solid only the widget pills during fullscreen reveal.
        readonly property var effectiveBarConfig: barWindow.fullscreenAutoHide && topBarCore.reveal
            ? Object.assign({}, barConfig, { widgetTransparency: 1.0 })
            : barConfig
""",
)

replace_once(
    "DBarContent config",
    """                    DBarContent {
                        id: topBarContent
                        barWindow: barWindow
                        rootWindow: barWindow.rootWindow
                        barConfig: barWindow.barConfig
""",
    """                    DBarContent {
                        id: topBarContent
                        barWindow: barWindow
                        rootWindow: barWindow.rootWindow
                        barConfig: topBarCore.effectiveBarConfig
""",
)

with open(dst, "w", encoding="utf-8") as f:
    f.write(text)
PY

hash_file="$shell_dir/.plain-keycaps.sha256"
new_hash="$({
    sha256sum "$shell_dir/Common/KeyUtils.js"
    sha256sum "$shell_dir/Modules/DBar/DBarBody.qml"
} | sha256sum | cut -d' ' -f1)"
changed=0
if [[ ! -f "$hash_file" ]] || [[ "$(cat "$hash_file")" != "$new_hash" ]]; then
    changed=1
fi
printf '%s\n' "$new_hash" > "$hash_file"

# DMS 2.x no longer ships a mango-session.target, but old enablement runs left
# a dangling dms.service symlink there that `dms doctor` still reports.
mango_wants="$HOME/.config/systemd/user/mango-session.target.wants"
if [[ -d "$mango_wants" ]]; then
    rm -f "$mango_wants/dms.service"
    rmdir "$mango_wants" 2>/dev/null || true
    systemctl --user daemon-reload || true
fi

if command -v systemctl >/dev/null 2>&1 && systemctl --user is-active --quiet dms.service 2>/dev/null; then
    systemctl --user daemon-reload
    if ((changed)) || ! systemctl --user show -p Environment --value dms.service 2>/dev/null | grep -q 'DMS_SHELL_DIR='; then
        systemctl --user restart dms.service
    fi
fi
