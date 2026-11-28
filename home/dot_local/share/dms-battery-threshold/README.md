# DMS battery threshold module (deprecated)

Digantikan oleh `dms-companion` di
`~/Projects/Developments/Packaging/dms-companion`. Setelah modul baru terpasang,
jalankan `dms-companion uninstall-user` + install system baru, lalu modul ini
boleh di-trash.

Satu modul untuk menerapkan `batteryChargeLimit` dari DMS ke sysfs saat boot.
Scope hanya threshold baterai. Tidak menyentuh brightness, gamma, clight,
service DMS, atau KDE Connect.

## Masalah

Slider DMS hanya menyimpan nilai ke `~/.config/dms/settings.json`. Hardware
baru ditulis tombol **Apply to hardware** lewat `pkexec sh -c ...`. Itu sebabnya
nilai 80 bisa hilang setelah reboot.

Polkit saja tidak bisa menjalankan apa pun saat boot. Modul ini memakai satu
helper dengan tiga trigger:

- `dms-battery-threshold.service` (root, oneshot) saat boot.
- `dms-battery-threshold-apply` dari terminal.
- tombol **Apply to hardware** di DMS, lewat shim `~/.local/bin/pkexec`.

Semua jalur masuk helper yang sama: satu logika, satu aturan polkit.

## Install

Satu kali saja, butuh sudo:

```sh
sudo ~/.local/share/dms-battery-threshold/install.sh
```

Kalau modul sudah terpasang, jalankan lagi perintah itu untuk menambah shim
`pkexec` DMS. Setelah itu atur ulang persentase di DMS Settings → Battery.
Boot berikutnya akan menulis nilai tersebut ke `charge_control_end_threshold`
(jika tidak ada, fallback ke `charge_stop_threshold`). File
`charge_control_limit_max` sengaja tidak dipakai karena satuannya mikroampere,
bukan persentase.

## Pakai

Tombol **Apply to hardware** di DMS sekarang lewat helper, tanpa password.
Bisa juga dari terminal, dari sesi aktif:

```sh
dms-battery-threshold-apply
```

Cek hasil:

```sh
cat /sys/class/power_supply/BAT0/charge_control_end_threshold
systemctl status dms-battery-threshold.service
pkaction --action-id dev.duxlabs.dms.battery-threshold.apply --verbose
```

Simulasi tanpa menulis sysfs:

```sh
~/.local/share/dms-battery-threshold/helper.py --dry-run
```

## File yang dipasang

- `/usr/local/libexec/dms-battery-threshold` — helper root, validasi 50–100.
- `/usr/local/bin/dms-battery-threshold-apply` — wrapper `pkexec`.
- `~/.local/bin/pkexec` — shim untuk tombol DMS; sisanya diteruskan ke `/usr/bin/pkexec`.
- `/usr/share/polkit-1/actions/dev.duxlabs.dms.battery-threshold.policy` — aksi polkit.
- `/etc/polkit-1/rules.d/49-dms-battery-threshold.rules` — izin tanpa password untuk user `anifyuli` saat sesi aktif.
- `/etc/systemd/system/dms-battery-threshold.service` — apply saat boot.

## Catatan

Shim hanya mencocokkan pola `pkexec sh -c ...` milik DMS untuk threshold
(`/sys/class/power_supply/BAT...` + `charge_control_end_threshold` + `echo`).
Argumen lain diteruskan apa adanya ke `/usr/bin/pkexec`. Tidak ada izin polkit
untuk `sh`, jadi tidak ada root shell baru.

## Uninstall

```sh
sudo ~/.local/share/dms-battery-threshold/uninstall.sh
```
