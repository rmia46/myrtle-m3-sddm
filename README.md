# Myrtle M3 Expressive — SDDM Theme

A standalone **Qt6/QML Material 3 Expressive** login theme for [SDDM](https://github.com/sddm/sddm) (0.21+).

No wallpaper required — uses a seamless, looping procedural tonal gradient with floating morphing M3 geometric shapes, an 8-lobe scalloped profile container, cycling M3 password shapes with smooth enter/exit animations, clean session naming, and a subtle philosophy quote bar.

## Features

- **Abstract M3 Expressive backdrop** — continuously shifting tonal gradient + floating morphing geometric shapes (seamless periodic loop, zero jumps/resets).
- **Material 3 password shapes** — each character renders as a cycling geometric shape (cookie, diamond, plectrum, clover, squircle, circle) with incremental `ListModel` enter & exit animations so existing characters never flash.
- **Scalloped profile container** — 8-lobe M3 cookie avatar badge with a rotating outer halo ring and a user switcher menu.
- **Morph-shaped Sign In arrow** — expressive rotating/morphing submit button right beside the password field.
- **Clean session picker** — strips desktop file paths and formats names cleanly (e.g. `Hyprland UWSM`, `Hyprland`, `KDE Plasma`, `GNOME`).
- **Power & TTY controls** — **Suspend**, **Restart**, **Shut down** menu (always visible) plus a subtle **TTY** hint pill (`Ctrl+Alt+F2` / `Ctrl+Alt+F1`).
- **Random philosophy quote bar** — curated low-opacity quotes across morality, universalism, politics, freedom, and stoicism (click to cycle).
- **100% standalone** — works out of the box with plain hex tokens in `theme.conf`. Optional `sync-theme.sh` pulls live colors from Mandara/Myrtle's `~/.cache/mandara/themes/gtk.css`.

## Requirements

- `sddm` (`0.21+`)
- `qt6-base`, `qt6-declarative` (provides `QtQuick.Effects`)
- Recommended fonts: `Inter`, `Inter Display` (falls back cleanly to system sans)

## Quick Install (Interactive)

Works in one command — lets you choose **Dark/Light**, **Color Preset / Dynamic**, activation, and preview, asking for `sudo` only when writing to `/usr/share/sddm/themes/`.

**Bash / Zsh:**
```bash
curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh && bash /tmp/install-myrtle-sddm.sh && rm -f /tmp/install-myrtle-sddm.sh
```

**Fish:**
```fish
curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh; and bash /tmp/install-myrtle-sddm.sh; and rm -f /tmp/install-myrtle-sddm.sh
```

### Or from a local clone

```bash
git clone https://github.com/rmia46/myrtle-m3-sddm.git
cd myrtle-m3-sddm
./install.sh
```

This installs the theme to `/usr/share/sddm/themes/myrtle-m3` and activates it via `/etc/sddm.conf.d/myrtle.conf` without overwriting existing SDDM drop-in configs.

## Preview

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/myrtle-m3
```

## Light Mode, Color Presets & Dynamic Mode

Toggle **Dark / Light** and presets persistently via `install.sh` or `theme.conf` (`ColorMode=light|dark`, `ColorPreset=...`).

> Because SDDM greeters cannot write back to `/usr/share/sddm/themes/`, the live top-right switcher is hidden by default (`ShowThemeSwitcher=false`). Set `ShowThemeSwitcher=true` in `theme.conf` (or opt in during `install.sh`) if you want to preview themes live on the login screen.

| Preset | Description |
| :--- | :--- |
| `dynamic` | Smoothly cycles through Fjord → Wisteria → Blossom → Terracotta → Moss (60 s seamless loop) |
| `fjord` | Cool tonal blue |
| `wisteria` | Soft twilight lavender |
| `blossom` | Muted dusty rose |
| `terracotta` | Warm desert clay |
| `moss` | Calm botanical sage |
| `obsidian` | Minimal monochrome slate |
| `custom` | Uses the hex tokens below (or synced by `sync-theme.sh`) |

Edit the `[General]` section in `theme.conf`:

```ini
ColorMode=dark
ColorPreset=dynamic

Surface=#101418
SurfaceContainerLow=#191c20
SurfaceContainer=#1d2024
SurfaceContainerHigh=#272a2f
OnSurface=#e0e2e8
OnSurfaceVariant=#b9bec7
Primary=#9ecafc
OnPrimary=#003355
Outline=#8c9199
Error=#ff9797
```

To persist a mode or preset from the terminal:

```bash
./sync-theme.sh --mode light --preset wisteria
```

### Optional: Sync with Mandara / Myrtle

If you use Mandara/Myrtle, run:

```bash
./sync-theme.sh
```

to sync the active Material 3 palette from `~/.cache/mandara/themes/gtk.css` into `/usr/share/sddm/themes/myrtle-m3/theme.conf`.
