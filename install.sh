#!/bin/sh
set -e

REPO_RAW_URL="${REPO_RAW_URL:-https://raw.githubusercontent.com/ikhsanh/fixttl/main}"
SCRIPT_DIR="/usrdata/scripts"
SCRIPT_PATH="$SCRIPT_DIR/ttl-override"
SERVICE_DIR="/lib/systemd/system"
SERVICE_PATH="$SERVICE_DIR/ttl-override.service"

if [ "$(id -u)" -ne 0 ]; then
    echo "[ERROR] Jalankan installer ini sebagai root."
    exit 1
fi

download_file() {
    url="$1"
    dest="$2"
    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$dest"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$dest" "$url"
    else
        echo "[ERROR] curl atau wget tidak ditemukan."
        exit 1
    fi
}

echo "==> Memasang TTL Override untuk modem Quectel..."

TMP_DIR="$(mktemp -d 2>/dev/null || echo "/tmp/ttl-override-install-$$")"
mkdir -p "$TMP_DIR"
cleanup() {
    rm -rf "$TMP_DIR"
}
trap cleanup EXIT INT TERM

if [ -f "./ttl-override" ] && [ -f "./ttl-override.service" ]; then
    echo "==> Menggunakan file lokal dari direktori saat ini..."
    cp "./ttl-override" "$TMP_DIR/ttl-override"
    cp "./ttl-override.service" "$TMP_DIR/ttl-override.service"
else
    echo "==> Mengunduh file dari GitHub..."
    download_file "$REPO_RAW_URL/ttl-override" "$TMP_DIR/ttl-override"
    download_file "$REPO_RAW_URL/ttl-override.service" "$TMP_DIR/ttl-override.service"
fi

if [ ! -s "$TMP_DIR/ttl-override" ] || [ ! -s "$TMP_DIR/ttl-override.service" ]; then
    echo "[ERROR] File hasil unduhan kosong atau tidak valid."
    exit 1
fi

echo "==> Memasang ttl-override ke $SCRIPT_PATH..."
mkdir -p "$SCRIPT_DIR"
cp "$TMP_DIR/ttl-override" "$SCRIPT_PATH"
chmod 755 "$SCRIPT_PATH"

if ! (mkdir -p "$SERVICE_DIR" 2>/dev/null && touch "$SERVICE_DIR/.write_test_$$" 2>/dev/null && rm -f "$SERVICE_DIR/.write_test_$$"); then
    echo "==> $SERVICE_DIR read-only, mencoba remount rootfs sebagai rw..."
    mount -o remount,rw / 2>/dev/null || {
        echo "[ERROR] $SERVICE_DIR tidak bisa ditulisi. Jalankan: mount -o remount,rw /"
        exit 1
    }
    mkdir -p "$SERVICE_DIR"
fi

echo "==> Memasang ttl-override.service ke $SERVICE_PATH..."
cp "$TMP_DIR/ttl-override.service" "$SERVICE_PATH"
chmod 644 "$SERVICE_PATH"

echo "==> Mengaktifkan dan menjalankan service via systemctl..."
systemctl daemon-reload
systemctl enable ttl-override.service
systemctl restart ttl-override.service

echo ""
echo "[OK] Instalasi TTL Override selesai!"
echo "Cek status service: systemctl status ttl-override.service"
