# Myrtle M3

A calm, fluid **Material 3 Expressive** login theme for [SDDM](https://github.com/sddm/sddm) (`0.21+`, Qt6).

No wallpaper needed — everything you see is drawn procedurally with smooth gradients, floating shapes that gently morph on their own, cycling M3 password indicators, and a quiet philosophy quote at the bottom.

![Myrtle M3 — Fjord Dark](assets/hero.jpg)

## Variants

Every preset works in both **Dark** and **Light** mode — or pick **`dynamic`** to let the colors flow through all of them smoothly.

| Light · Wisteria | Dark · Moss | Dark · Terracotta |
| :---: | :---: | :---: |
| ![Light Wisteria](assets/variant-light.jpg) | ![Dark Moss](assets/variant-moss.jpg) | ![Dark Terracotta](assets/variant-terracotta.jpg) |

## What You Get

- **Procedural morphing background** — smooth shifting tonal gradient with floating geometric shapes that morph independently (passing swiftly through a pure circle so they never look deformed) and respond to subtle mouse parallax and typing.
- **M3 password shapes** — every character pops in as a cycling shape (cookie, diamond, plectrum, clover, squircle, circle) and fades out smoothly when you press backspace. Only the changed character animates.
- **Scalloped profile carousel** — your avatar sits inside an 8-lobe M3 cookie badge with a rotating halo. If you have multiple users, clean inline chevrons and morphing dots switch between them without blocking the password field.
- **Clean session names** — strips `.desktop` paths and formats names nicely (`Hyprland UWSM`, `Hyprland`, `KDE Plasma`, `GNOME`).
- **Power & TTY controls** — **Suspend**, **Restart**, and **Shut down** menu plus a quiet **TTY** hint pill (`Ctrl+Alt+F2` / `Ctrl+Alt+F1`).
- **Philosophy quotes** — curated low-opacity quotes across ethics, universalism, politics, and stoicism. Click one to skip to the next.
- **100% standalone** — works without Mandara or any external color generator. If you *do* use Mandara/Myrtle, `sync-theme.sh` pulls your live palette automatically.

## Quick Install

One command runs an interactive installer. You pick **Dark/Light**, your **preset (or Dynamic)**, whether to enable the preview switcher, and it only asks for `sudo` when copying files to `/usr/share/sddm/themes/`.

**Bash / Zsh:**
```bash
curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh && bash /tmp/install-myrtle-sddm.sh && rm -f /tmp/install-myrtle-sddm.sh
```

**Fish:**
```fish
curl -fsSL https://raw.githubusercontent.com/rmia46/myrtle-m3-sddm/main/install.sh -o /tmp/install-myrtle-sddm.sh; and bash /tmp/install-myrtle-sddm.sh; and rm -f /tmp/install-myrtle-sddm.sh
```

**Or clone it:**
```bash
git clone https://github.com/rmia46/myrtle-m3-sddm.git
cd myrtle-m3-sddm
./install.sh
```

## Preview

```bash
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/myrtle-m3
```

## Customize

Open `/usr/share/sddm/themes/myrtle-m3/theme.conf` (or use `sync-theme.sh`):

```ini
ColorMode=dark          # dark | light
ColorPreset=dynamic     # dynamic | fjord | wisteria | blossom | terracotta | moss | obsidian | custom
ShowThemeSwitcher=false # true shows a live preview switcher in the top-right
```

| Preset | Vibe |
| :--- | :--- |
| `dynamic` | Smoothly flows through Fjord → Wisteria → Blossom → Terracotta → Moss |
| `fjord` | Cool tonal blue |
| `wisteria` | Soft twilight lavender |
| `blossom` | Muted dusty rose |
| `terracotta` | Warm desert clay |
| `moss` | Calm botanical sage |
| `obsidian` | Minimal monochrome slate |
| `custom` | Uses your own hex tokens from `theme.conf` |

> SDDM greeters can't write back to `/usr/share/sddm/themes/`, so any changes made with `ShowThemeSwitcher=true` reset on reboot. Run `install.sh` or `sync-theme.sh` to make a choice permanent:

```bash
./sync-theme.sh --mode light --preset wisteria
```

### Sync with Mandara / Myrtle

If you run Mandara or Myrtle, just run:

```bash
./sync-theme.sh
```

It pulls your active palette from `~/.cache/mandara/themes/gtk.css` into `theme.conf`.

## Requirements

- `sddm` `0.21+`
- `qt6-base`, `qt6-declarative` (for `QtQuick.Effects`)
- Optional fonts: `Inter`, `Inter Display` (falls back cleanly to your system sans font)

## License

[MIT](LICENSE)
