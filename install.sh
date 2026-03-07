#!/bin/bash
# install.sh — Install proton-drive-bridge systemd user service
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
UNIT_NAME="proton-drive-bridge@.service"
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
MOUNT_POINT="$HOME/ProtonDrive"

echo "[+] Creating mount point: $MOUNT_POINT"
mkdir -p "$MOUNT_POINT"

echo "[+] Installing systemd user unit to $SYSTEMD_USER_DIR/"
mkdir -p "$SYSTEMD_USER_DIR"
cp "$SCRIPT_DIR/$UNIT_NAME" "$SYSTEMD_USER_DIR/$UNIT_NAME"

echo "[+] Reloading systemd user daemon..."
systemctl --user daemon-reload

echo ""
echo "[✓] Installation complete."
echo ""
echo "To start the mount, run:"
echo "  systemctl --user start proton-drive-bridge@\$USER.service"
echo ""
echo "To enable the mount at login, run:"
echo "  systemctl --user enable proton-drive-bridge@\$USER.service"
