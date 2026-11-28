# Dotfiles

My personal dotfiles managed with [chezmoi](https://github.com/twpayne/chezmoi).

This repository contains user-space configuration files such as shell, terminal,
editor, and desktop-session settings, designed to be reproducible across
multiple machines. Host differences are expressed with `.chezmoi.hostname`
templates and data in `.chezmoidata/packages.yaml`, not separate branches.

## Included Configurations

### User-level configs

- Btop
- Fastfetch
- Fish shell
- Glow
- Kitty
- Konsole
- Mise
- Neovim
- SSH client
- Tmux
- Zed editor (ThinkPad-L15G2a only)

### Desktop and session configs

- DMS: `~/.config/dms` (`settings.json`, `clsettings.json`,
  `plugin_settings.json`, `plugins.lock.json`, `firefox.css`, `themes/`)
- Niri: `~/.config/niri/config.kdl` and `~/.config/niri/dms/*.kdl`
- Qt5/Qt6: `~/.config/qt5ct/qt5ct.conf` and `~/.config/qt6ct/qt6ct.conf`,
  pointed at the palettes DMS generates and using compact 9pt IBM Plex Sans /
  BlexMono Nerd Font text
- Mango: `~/.config/mango/dms/*.conf`
- Supporting: `~/.config/environment.d/90-dms.conf` and
  `~/.config/xdg-desktop-portal/niri-portals.conf`
- systemd user overrides: `dms.service.d/override.conf` and
  `app-org.kde.kdeconnect.daemon@autostart.service.d/override.conf`
- `~/.local/share/dms-battery-threshold` (deprecated helper module, kept for
  reference; superseded by `dms-companion`)

DMS/Niri files are shared rather than host-gated. They are installed on every
host but consumed only where that session runs (currently ThinkPad-X280).

Kitty follows DMS light/dark changes automatically on Kitty 0.47+ through
`auto_reload_config`; no watcher service or helper script is needed. Generated
`dank-*.conf` files supply colors only — tab style is declared after the
includes in `dot_config/kitty/kitty.conf`, so DMS rewrites cannot change it.

Niri opens Kitty maximized to edges (bar stays visible) and includes the
DMS-managed `dms/windowrules.kdl`, so DMS Settings opens floating. Qt apps read
DMS palettes through `qt5ct`/`qt6ct` on the Niri host; Plasma hosts keep KDE's
platform theme. DMS may rewrite `color_scheme_path` and `icon_theme` in the Qt
configs at runtime, like it already does for DMS settings.

On ThinkPad-X280, `plasma-polkit-agent.service` is masked so root authorization
prompts use DMS's native polkit agent; Plasma hosts keep KDE's agent. SiriKali's
own volume-password dialog stays app-owned but follows DMS palette and font via
`qt6ct`. New Niri-spawned apps already get the Qt environment; a re-login makes
shell-launched apps inherit it too.

### Intentionally not managed

- `~/.config/dms/plugins/` — installed by DMS; one local checkout carries an
  unpublished Phone Connect patch and must stay local.
- DMS runtime state: `.firstlaunch`, `.changelog-2.1`, `~/.local/state/dms*`,
  theme copies, and GTK DMS backups.
- WakaTime config and API key (`.wakatime.cfg`, `.wakatime/`).
- Zed config on ThinkPad-X280 — host-local, ignored there.

## Host differences

Two hostnames are recognized: `ThinkPad-L15G2a` and `ThinkPad-X280`. Unknown
hosts get only the common configuration and no host-only packages/repos.

| Area | ThinkPad-L15G2a | ThinkPad-X280 |
| --- | --- | --- |
| Role | Development / web / Android / Docker workstation | Daily Niri + DMS desktop |
| Kernel | TKG zen2 preempt (`kernel-tkg-zen2-preempt`) | CachyOS preempt (`kernel-cachyos`, `kernel-cachyos-preempt`, addons) |
| Remi PHP stream | `remi-8.3` | `remi-7.4` |
| Host-only Copr repos | `gowall`, `thinkpad-l15g2a-suspend-fix`, TKG kernel | CachyOS kernel, `python-validity`, `ungoogled-chromium`, `audinux` |
| Host-only DNF repos | `google-cloud-sdk`, `k6-io` | `fedora-multimedia`, `mocktail`, `protonvpn-stable`, `virtio-win` |
| DNF repo overrides | none | MEGAsync priority `10`; `fedora-multimedia` excludes `akmod-v4l2loopback` |
| Extra packages | Docker CE, nginx, PostgreSQL, Android Studio, k6 | VS Code, `cava`, `dux-search`, `kf6-kimageformats`, `khal`, `plasma-workspace` (DMS doctor) |
| Extra Mise tools | `claude-code`, `firebase`, `flutter`, `gradle`, Java 21, `phpactor`, Go security tools, `golangci-lint`, `locust`, `frida-tools`, `objection`, `sqlmap`, `trivy`, `ngrok`; Docker bootstrap hook | none |
| Fish environment | `ANDROID_HOME`, `ANDROID_AVD_HOME`, `ANDROID_SDK_ROOT`, SDK tool paths | none |
| SSH | `myvps` only | also Sirojulanam server and `gitlab-sirojulanam` (IP/port prompted once) |
| Prompted Chezmoi data | `myvps_ip` | `myvps_ip`, `sirojulanam_server_ip`, `sirojulanam_server_port` |
| Zed config | managed | ignored (host-local) |

Where each difference lives:

- `.chezmoidata/packages.yaml` — common and per-host packages, Copr repos,
  DNF repo files, and repo overrides.
- `.chezmoi.toml.tmpl` — prompted data (Sirojulanam values only on X280).
- `.chezmoiscripts/` — package, repo, Mise, Soar, and TPM bootstrap; the
  package/repo scripts are host-aware.
- `dot_config/mise/config.toml.tmpl` — host-specific tools and hooks.
- `dot_config/private_fish/config.fish.tmpl` — Android SDK environment.
- `private_dot_ssh/config.tmpl` — Sirojulanam SSH entries.
- `.chezmoiignore` — Zed on X280 plus the DMS exclusions above.

## Preview

Konsole terminal appearance:

![Konsole screenshot](assets/screenshot.png)
