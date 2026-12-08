# Aether Mist — KDE Plasma 6 Complete Theme Suite

<p align="center">
  <img src="assets/aether-logo.png" alt="Aether Mist Logo" width="128">
</p>

A calm, minimalist twilight and morning-mist theme ecosystem for **KDE Plasma 6** (Qt 6, Wayland & X11), **SDDM**, and **Plymouth**. Designed to feel airy, quiet, and distraction-free with gentle floating mist animations.

![Desktop Preview](assets/previews/05-desktop-suite.png)

## Included Modules

| Module | Description |
| :--- | :--- |
| `Aether-Mist-Global` | Look-and-Feel package, calm ripple KSplash & floating Top Bar + Dock layout |
| `Aether-Mist-SDDM` | Minimal frosted-glass twilight SDDM login theme (Qt 6) |
| `Aether-Mist-Boot-Splash` | Quiet breathing halo Plymouth boot splash & LUKS2 passphrase card |
| `Aether-Mist-Wallpaper` | Serene animated Plasma 6 wallpaper with Dark/Light modes & custom logo support |
| `Aether-Mist-Colors` | `AetherMistDark` & `AetherMistLight` KDE color schemes |
| `Aether-Mist-Plasma` | Frosted twilight Plasma panels, tooltips, dialogs, and slim scrollbars |
| `Aether-Mist-Aurorae` | Soft-rounded `1.2px` rimmed Aurorae 6 window decorations |
| `Aether-Mist-Icons` | Minimalist frosted-slate SVG folder & place icons |
| `Aether-Mist-Cursors` | Smooth twilight X11/Wayland pointers & calm dual-halo spinner |

## Previews

| Wallpaper (Dark Twilight) | Wallpaper (Light Mist) |
| :---: | :---: |
| ![Wallpaper Dark](assets/previews/01-wallpaper-dark.png) | ![Wallpaper Light](assets/previews/02-wallpaper-light.png) |

| SDDM Login Screen | Plymouth Boot Splash & LUKS2 |
| :---: | :---: |
| ![SDDM Login](assets/previews/03-sddm-login.png) | ![Boot Splash](assets/previews/04-boot-splash.png) |

| KSplash Desktop Intro |
| :---: |
| ![KSplash](assets/previews/06-ksplash.png) |

## Installation

```bash
# Desktop theme only (Dark Twilight default)
./install-aether-mist.sh --desktop

# Desktop theme in Light Mist mode
./install-aether-mist.sh --desktop --light

# Full system install (Desktop + SDDM + Plymouth boot splash via sudo)
./install-aether-mist.sh --all

# Uninstall & restore Breeze defaults
./install-aether-mist.sh --uninstall
```

## Customization

- **Desktop Wallpaper** (Right-click desktop → *Configure Desktop and Wallpaper*):
  Switch between **Dark Twilight** and **Light Mist**, pick or browse any custom center logo, toggle the halo ripple or floating motes, choose clock placement, and configure fullscreen auto-pause.
- **Swap Logo Across System Modules (SDDM, Boot Splash, KSplash, Start Icon)**:
  ```bash
  python3 scripts/set-logo.py /path/to/your-logo.png
  ```
- **SDDM Config**: Edit `LogoPath`, `SubtitleText`, `Clock24Hour`, `EnableEffects`, and `IdleDimSeconds` in `Aether-Mist-SDDM/theme.conf`.

---
**Author:** Eng. Mohamed Alzarzour ([moha5o.me](https://www.moha5o.me))  
**License:** [MIT](LICENSE)
