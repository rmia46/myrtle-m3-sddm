#!/usr/bin/env bash
set -euo pipefail

# Syncs Myrtle's live Material 3 palette (~/.cache/mandara/themes/gtk.css)
# and active wallpaper (~/.config/mandara/config.toml) into the Myrtle M3 SDDM theme.
#
# Usage:
#   ./sync-theme.sh           # syncs to /usr/share/sddm/themes/myrtle-m3 (uses sudo if needed)
#   ./sync-theme.sh --local   # syncs into this repo directory instead

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="/usr/share/sddm/themes/myrtle-m3"
PRESET=""
MODE=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --local)
            TARGET_DIR="$SCRIPT_DIR"
            shift
            ;;
        --preset)
            PRESET="${2:-}"
            shift 2
            ;;
        --mode)
            MODE="${2:-}"
            shift 2
            ;;
        *)
            echo "Unknown argument: $1" >&2
            echo "Usage: $0 [--local] [--mode dark|light] [--preset custom|dynamic|fjord|wisteria|blossom|terracotta|moss|obsidian]" >&2
            exit 1
            ;;
    esac
done

if [[ -n "$PRESET" || -n "$MODE" ]]; then
    if [[ -n "$PRESET" ]]; then
        case "$PRESET" in
            custom|dynamic|fjord|wisteria|blossom|terracotta|moss|obsidian) ;;
            *)
                echo "Invalid preset '$PRESET'. Choose: custom, dynamic, fjord, wisteria, blossom, terracotta, moss, obsidian" >&2
                exit 1
                ;;
        esac
    fi
    if [[ -n "$MODE" ]]; then
        case "$MODE" in
            dark|light) ;;
            *)
                echo "Invalid mode '$MODE'. Choose: dark, light" >&2
                exit 1
                ;;
        esac
    fi
    TMP_PRESET="$(mktemp)"
    trap 'rm -f "$TMP_PRESET"' EXIT
    cp "$SCRIPT_DIR/theme.conf" "$TMP_PRESET"
    if [[ -n "$PRESET" ]]; then
        if grep -q "^ColorPreset=" "$TMP_PRESET"; then
            sed -i "s|^ColorPreset=.*|ColorPreset=${PRESET}|" "$TMP_PRESET"
        else
            echo "ColorPreset=${PRESET}" >> "$TMP_PRESET"
        fi
    fi
    if [[ -n "$MODE" ]]; then
        if grep -q "^ColorMode=" "$TMP_PRESET"; then
            sed -i "s|^ColorMode=.*|ColorMode=${MODE}|" "$TMP_PRESET"
        else
            echo "ColorMode=${MODE}" >> "$TMP_PRESET"
        fi
    fi
    SUDO=""
    if [[ ! -w "$TARGET_DIR" && "$TARGET_DIR" != "$SCRIPT_DIR" ]]; then
        SUDO="sudo"
    fi
    $SUDO mkdir -p "$TARGET_DIR"
    $SUDO install -m 0644 "$TMP_PRESET" "$TARGET_DIR/theme.conf"
    echo "Updated $TARGET_DIR/theme.conf (${MODE:+ColorMode=$MODE }${PRESET:+ColorPreset=$PRESET})"
    exit 0
fi

GTK_CSS="${HOME}/.cache/mandara/themes/gtk.css"
MANDARA_CFG="${HOME}/.config/mandara/config.toml"

get_css_color() {
    local name="$1" fallback="$2"
    if [[ -f "$GTK_CSS" ]]; then
        local val
        val="$(grep -E "^@define-color[[:space:]]+${name}[[:space:]]+#[0-9a-fA-F]{6};" "$GTK_CSS" | head -n1 | sed -E 's/.*(#[0-9a-fA-F]{6});/\1/')"
        if [[ -n "$val" ]]; then
            echo "$val"
            return
        fi
    fi
    echo "$fallback"
}

get_wallpaper_path() {
    if [[ -f "$MANDARA_CFG" ]]; then
        awk '
            /^\[wallpaper\]/ { in_wp=1; next }
            /^\[/ { in_wp=0 }
            in_wp && /^[[:space:]]*path[[:space:]]*=/ {
                sub(/^[[:space:]]*path[[:space:]]*=[[:space:]]*"/, "")
                sub(/".*$/, "")
                print
                exit
            }
        ' "$MANDARA_CFG"
    fi
}

SURFACE="$(get_css_color window_bg_color "#101418")"
SURFACE_LOW="$(get_css_color sidebar_bg_color "#191c20")"
SURFACE_CARD="$(get_css_color card_bg_color "#1d2024")"
SURFACE_HIGH="$(get_css_color popover_bg_color "#272a2f")"
ON_SURFACE="$(get_css_color window_fg_color "#e0e2e8")"
PRIMARY="$(get_css_color accent_color "#9ecafc")"
ON_PRIMARY="$(get_css_color accent_fg_color "#003355")"
ERROR="$(get_css_color error_color "#ff9797")"

WP_PATH="$(get_wallpaper_path)"
WP_PATH="${WP_PATH/#\~/$HOME}"
BG_NAME="background.jpg"

TMP_CONF="$(mktemp)"
trap 'rm -f "$TMP_CONF"' EXIT

cp "$SCRIPT_DIR/theme.conf" "$TMP_CONF"
set_key() {
    local key="$1" val="$2"
    if grep -q "^${key}=" "$TMP_CONF"; then
        sed -i "s|^${key}=.*|${key}=${val}|" "$TMP_CONF"
    else
        echo "${key}=${val}" >> "$TMP_CONF"
    fi
}

if [[ -n "$WP_PATH" && -f "$WP_PATH" ]]; then
    ext="${WP_PATH##*.}"
    BG_NAME="background.${ext,,}"
fi

set_key "Background" "$BG_NAME"
set_key "Surface" "$SURFACE"
set_key "SurfaceContainerLow" "$SURFACE_LOW"
set_key "SurfaceContainer" "$SURFACE_CARD"
set_key "SurfaceContainerHigh" "$SURFACE_HIGH"
set_key "OnSurface" "$ON_SURFACE"
set_key "Primary" "$PRIMARY"
set_key "OnPrimary" "$ON_PRIMARY"
set_key "Error" "$ERROR"

SUDO=""
if [[ ! -w "$TARGET_DIR" && "$TARGET_DIR" != "$SCRIPT_DIR" ]]; then
    SUDO="sudo"
fi

$SUDO mkdir -p "$TARGET_DIR"
$SUDO install -m 0644 "$TMP_CONF" "$TARGET_DIR/theme.conf"

if [[ -n "$WP_PATH" && -f "$WP_PATH" ]]; then
    $SUDO install -m 0644 "$WP_PATH" "$TARGET_DIR/$BG_NAME"
    echo "Synced wallpaper: $WP_PATH -> $TARGET_DIR/$BG_NAME"
else
    echo "Warning: wallpaper not found ($WP_PATH); kept existing background" >&2
fi

echo "Synced Myrtle M3 palette -> $TARGET_DIR/theme.conf (Primary=$PRIMARY, Surface=$SURFACE)"
