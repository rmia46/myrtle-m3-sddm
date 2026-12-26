#!/usr/bin/env bash
set -euo pipefail

# Interactive installer for Myrtle M3 Expressive SDDM Theme
# Works both from a local clone and when downloaded via curl:
#   bash: curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh && bash /tmp/install-myrtle-sddm.sh
#   fish: curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh; and bash /tmp/install-myrtle-sddm.sh

REPO_RAW="https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main"
TARGET_DIR="/usr/share/sddm/themes/myrtle-m3"
CONF_FILE="/etc/sddm.conf.d/myrtle.conf"

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Colors (only when stdout is a TTY)
if [[ -t 1 ]]; then
    BOLD="\033[1m"
    ACCENT="\033[38;2;158;202;252m"
    GREEN="\033[32m"
    YELLOW="\033[33m"
    RED="\033[31m"
    RESET="\033[0m"
else
    BOLD="" ACCENT="" GREEN="" YELLOW="" RED="" RESET=""
fi

echo -e "${BOLD}${ACCENT}Myrtle M3 Expressive — SDDM Theme Installer${RESET}"
echo

# 1. Dependency checks
if ! command -v sddm >/dev/null 2>&1; then
    echo -e "${YELLOW}Warning:${RESET} 'sddm' binary not found in PATH."
fi
if ! command -v sddm-greeter-qt6 >/dev/null 2>&1; then
    echo -e "${YELLOW}Warning:${RESET} 'sddm-greeter-qt6' not found. Make sure SDDM 0.21+ with Qt6 is installed."
fi

# 2. Fetch theme files if running standalone via curl
fetch_file() {
    local name="$1"
    mkdir -p "$(dirname "$TMP_DIR/$name")"
    if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/$name" ]]; then
        cp "$SCRIPT_DIR/$name" "$TMP_DIR/$name"
    else
        curl -fsSL "$REPO_RAW/$name" -o "$TMP_DIR/$name"
    fi
}

echo "Preparing theme files..."
fetch_file "metadata.desktop"
fetch_file "Main.qml"
fetch_file "theme.conf"
fetch_file "components/qmldir"
fetch_file "components/ThemeEngine.qml"
fetch_file "components/MorphBlob.qml"
fetch_file "components/AmbientBackground.qml"
fetch_file "components/PasswordShapes.qml"
fetch_file "components/Quotes.js"
fetch_file "sync-theme.sh" || true
echo

# 3. Interactive choices (read from /dev/tty when available)
ask() {
    local prompt="$1" default="$2" reply=""
    if [[ -r /dev/tty ]]; then
        read -r -p "$prompt" reply < /dev/tty || true
    fi
    echo "${reply:-$default}"
}

echo -e "${BOLD}Choose Color Mode:${RESET}"
echo "  1) Dark  (default)"
echo "  2) Light"
mode_choice="$(ask "Select [1-2] (default 1): " "1")"
case "$mode_choice" in
    2|light|Light) COLOR_MODE="light" ;;
    *)             COLOR_MODE="dark" ;;
esac
echo

echo -e "${BOLD}Choose Color Preset:${RESET}"
echo "  1) Dynamic     (fluidly cycles palettes, default)"
echo "  2) Fjord       (cool tonal blue)"
echo "  3) Wisteria    (soft twilight lavender)"
echo "  4) Blossom     (muted dusty rose)"
echo "  5) Terracotta  (warm desert clay)"
echo "  6) Moss        (calm botanical sage)"
echo "  7) Obsidian    (minimal monochrome slate)"
echo "  8) Custom      (uses theme.conf / Mandara palette)"
preset_choice="$(ask "Select [1-8] (default 1): " "1")"
case "$preset_choice" in
    2|fjord)      COLOR_PRESET="fjord" ;;
    3|wisteria)   COLOR_PRESET="wisteria" ;;
    4|blossom)    COLOR_PRESET="blossom" ;;
    5|terracotta) COLOR_PRESET="terracotta" ;;
    6|moss)       COLOR_PRESET="moss" ;;
    7|obsidian)   COLOR_PRESET="obsidian" ;;
    8|custom)     COLOR_PRESET="custom" ;;
    *)            COLOR_PRESET="dynamic" ;;
esac
echo

# Apply selections to temp theme.conf
set_conf_key() {
    local key="$1" val="$2"
    if grep -q "^${key}=" "$TMP_DIR/theme.conf"; then
        sed -i "s|^${key}=.*|${key}=${val}|" "$TMP_DIR/theme.conf"
    else
        echo "${key}=${val}" >> "$TMP_DIR/theme.conf"
    fi
}
set_conf_key "ColorMode" "$COLOR_MODE"
set_conf_key "ColorPreset" "$COLOR_PRESET"

switcher_ans="$(ask "Show live theme switcher in top-right (preview only, resets on reboot)? [y/N]: " "N")"
if [[ "$switcher_ans" =~ ^[Yy]$ ]]; then
    set_conf_key "ShowThemeSwitcher" "true"
else
    set_conf_key "ShowThemeSwitcher" "false"
fi

activate_ans="$(ask "Activate theme in $CONF_FILE? [Y/n]: " "Y")"

# 4. Install files (prompting for sudo only when needed)
echo
echo -e "Installing to ${BOLD}$TARGET_DIR${RESET} (mode=${COLOR_MODE}, preset=${COLOR_PRESET})..."
sudo mkdir -p "$TARGET_DIR/components"
sudo install -m 0644 "$TMP_DIR/metadata.desktop" "$TARGET_DIR/metadata.desktop"
sudo install -m 0644 "$TMP_DIR/Main.qml" "$TARGET_DIR/Main.qml"
sudo install -m 0644 "$TMP_DIR/theme.conf" "$TARGET_DIR/theme.conf"
sudo install -m 0644 "$TMP_DIR/components/"* "$TARGET_DIR/components/"

# Optionally sync Mandara colors when Custom is chosen
if [[ "$COLOR_PRESET" == "custom" && -f "$TMP_DIR/sync-theme.sh" && -f "$HOME/.cache/mandara/themes/gtk.css" ]]; then
    echo "Detected Mandara palette — syncing live colors..."
    chmod +x "$TMP_DIR/sync-theme.sh"
    "$TMP_DIR/sync-theme.sh"
fi

# 5. Optionally activate via drop-in config
if [[ "$activate_ans" =~ ^[Yy]?$ ]]; then
    echo "Activating theme in $CONF_FILE..."
    sudo mkdir -p "$(dirname "$CONF_FILE")"
    sudo tee "$CONF_FILE" >/dev/null <<'EOF'
[Theme]
Current=myrtle-m3
EOF
    echo -e "${GREEN}✓ Theme activated.${RESET}"
else
    echo "Skipped activation. To enable later, add '[Theme]\\nCurrent=myrtle-m3' to $CONF_FILE."
fi

echo
echo -e "${GREEN}${BOLD}Done!${RESET} Preview anytime with:"
echo "  sddm-greeter-qt6 --test-mode --theme $TARGET_DIR"
echo

if command -v sddm-greeter-qt6 >/dev/null 2>&1; then
    preview_ans="$(ask "Launch preview window now? [y/N]: " "N")"
    if [[ "$preview_ans" =~ ^[Yy]$ ]]; then
        sddm-greeter-qt6 --test-mode --theme "$TARGET_DIR" &
    fi
fi
