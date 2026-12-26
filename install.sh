#!/usr/bin/env bash
set -euo pipefail

# Installs the Myrtle M3 SDDM theme and activates it via /etc/sddm.conf.d/myrtle.conf.
# Does not touch other files in /etc/sddm.conf.d/.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="/usr/share/sddm/themes/myrtle-m3"
CONF_FILE="/etc/sddm.conf.d/myrtle.conf"

echo "Installing Myrtle M3 SDDM theme to $TARGET_DIR..."
sudo mkdir -p "$TARGET_DIR"
sudo install -m 0644 "$SCRIPT_DIR/metadata.desktop" "$TARGET_DIR/metadata.desktop"
sudo install -m 0644 "$SCRIPT_DIR/Main.qml" "$TARGET_DIR/Main.qml"
sudo install -m 0644 "$SCRIPT_DIR/theme.conf" "$TARGET_DIR/theme.conf"

# Sync live M3 colors & current wallpaper
"$SCRIPT_DIR/sync-theme.sh"

# Activate theme cleanly with a drop-in override
echo "Activating theme in $CONF_FILE..."
sudo tee "$CONF_FILE" >/dev/null <<'EOF'
[Theme]
Current=myrtle-m3
EOF

echo "Done! Preview anytime with:"
echo "  sddm-greeter-qt6 --test-mode --theme $TARGET_DIR"
