# DMS plugin snapshots

Local fallback copies of the DMS plugins installed on **ThinkPad-X280**.
The live plugin tree (`~/.config/dms/plugins/`) is intentionally not managed by
chezmoi, so these archives preserve the exact revisions in case upstream changes
or a plugin repository disappears.

| Archive | Upstream | Commit |
| --- | --- | --- |
| `niriDS-3575e11.tar.gz` | https://github.com/hthienloc/dms-plugins (`niriDS`) | `3575e11e9ba494548b901c11b999a1f3f5718996` |
| `niriDSA-2c8347f.tar.gz` | https://github.com/jdkamalakar/DMS-Niri_Display_Settings | `2c8347fdee6188775ca74aad6b5bd1b6570bce41` |
| `cpuThermalIndicator-261457e.tar.gz` | https://github.com/zhtlancer/dms-cpu-thermal-indicator | `261457e37c40c9560a4649c4bd92715c315683ad` |
| `DankKDEConnect-b493ea1.tar.gz` | https://github.com/duxlabs-dev/dux-plugins (`DankKDEConnect`) | `b493ea1cc5e1bf0e2929589ae5a0815f7caaf519` |

`.git/` is not included; the commit column identifies the source revision.
The canonical reinstall path is still the tracked lockfile
`~/.config/dms/plugins.lock.json`:

```sh
dms plugins restore
```

If upstream is unreachable, restore a snapshot manually (run only on
ThinkPad-X280):

```sh
cd ~/.local/share/chezmoi/assets/dms-plugins
sha256sum -c SHA256SUMS
rm -rf ~/.config/dms/plugins/niriDS
tar -xzf niriDS-3575e11.tar.gz -C ~/.config/dms/plugins/
```

The DMS plugin `niriDS` supplies the mirror profile that calls
`wl-mirror --fullscreen-output <external> <internal>`. Keep the snapshot in sync
before updating that plugin.
