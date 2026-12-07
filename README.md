# Quectel Fix TTL (`ttl-override`)

Script dan systemd service untuk mengunci nilai TTL/Hop Limit paket keluar (`POSTROUTING`) ke `64` pada interface `rmnet+` di modem Quectel berbasis Linux.

## Isi Repository

- `ttl-override` — Script shell untuk menambah/menghapus rule `iptables` (TTL=64) dan `ip6tables` (HL=64), dipasang ke `/usrdata/scripts/ttl-override`
- `ttl-override.service` — Systemd unit yang berjalan setelah `ql-netd.service`, dipasang ke `/lib/systemd/system/ttl-override.service`
- `install.sh` — Installer otomatis (online maupun offline)
- `uninstall.sh` — Uninstaller otomatis

## Instalasi Online

Salin perintah berikut sesuai kebutuhan (repository `ikhsanh/fixttl`, branch `main`):

### Menggunakan `curl`
```sh
curl -fsSL https://raw.githubusercontent.com/ikhsanh/fixttl/main/install.sh | sh
```

### Menggunakan `wget`
```sh
wget -qO- https://raw.githubusercontent.com/ikhsanh/fixttl/main/install.sh | sh
```

## Uninstall Online

### Menggunakan `curl`
```sh
curl -fsSL https://raw.githubusercontent.com/ikhsanh/fixttl/main/uninstall.sh | sh
```

### Menggunakan `wget`
```sh
wget -qO- https://raw.githubusercontent.com/ikhsanh/fixttl/main/uninstall.sh | sh
```

## Instalasi Manual

1. Salin `ttl-override` ke `/usrdata/scripts/` dan beri izin eksekusi:
   ```sh
   mkdir -p /usrdata/scripts
   cp ttl-override /usrdata/scripts/ttl-override
   chmod +x /usrdata/scripts/ttl-override
   ```
2. Salin `ttl-override.service` ke `/lib/systemd/system/` dan aktifkan via `systemctl`:
   ```sh
   cp ttl-override.service /lib/systemd/system/ttl-override.service
   systemctl daemon-reload
   systemctl enable ttl-override.service
   systemctl start ttl-override.service
   ```

## Verifikasi

Cek status service:
```sh
systemctl status ttl-override.service
```

Cek rule iptables:
```sh
iptables -t mangle -L POSTROUTING -v -n
```
