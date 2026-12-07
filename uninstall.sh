#!/bin/sh
set -e

SCRIPT_DIR="/usrdata/scripts"
SCRIPT_PATH="$SCRIPT_DIR/ttl-override"
SERVICE_DIR="/lib/systemd/system"
SERVICE_PATH="$SERVICE_DIR/ttl-override.service"

if [ "$(id -u)" -ne 0 ]; then
    echo "[ERROR] Jalankan uninstaller ini sebagai root."
    exit 1
fi

echo "==> Menghapus TTL Override..."

if command -v systemctl >/dev/null 2>&1; then
    echo "==> Menghentikan dan menonaktifkan ttl-override.service..."
    systemctl stop ttl-override.service 2>/dev/null || true
    systemctl disable ttl-override.service 2>/dev/null || true
fi

if [ -x "$SCRIPT_PATH" ]; then
    echo "==> Menghapus aturan iptables/ip6tables TTL..."
    "$SCRIPT_PATH" stop 2>/dev/null || true
fi

if [ -f "$SERVICE_PATH" ]; then
    if ! (touch "$SERVICE_DIR/.write_test_$$" 2>/dev/null && rm -f "$SERVICE_DIR/.write_test_$$"); then
        echo "==> $SERVICE_DIR read-only, mencoba remount rootfs sebagai rw..."
        mount -o remount,rw / 2>/dev/null || {
            echo "[ERROR] $SERVICE_DIR tidak bisa ditulisi. Jalankan: mount -o remount,rw /"
            exit 1
        }
    fi
    echo "==> Menghapus $SERVICE_PATH..."
    rm -f "$SERVICE_PATH"
fi

if command -v systemctl >/dev/null 2>&1; then
    systemctl daemon-reload
    systemctl reset-failed 2>/dev/null || true
fi

if [ -f "$SCRIPT_PATH" ]; then
    echo "==> Menghapus $SCRIPT_PATH..."
    rm -f "$SCRIPT_PATH"
fi

rmdir "$SCRIPT_DIR" 2>/dev/null || true

echo ""
echo "[OK] TTL Override berhasil dihapus!"
