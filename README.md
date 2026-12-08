# Aether Mist

<p align="center">
  <img src="assets/aether-logo.png" alt="Aether Mist" width="110">
</p>

Minimal KDE Plasma 6 theme suite (Dark & Light) with SDDM login and Plymouth boot splash.

![Preview](assets/previews/05-desktop-suite.png)

| Dark | Light |
| :---: | :---: |
| ![Dark](assets/previews/01-wallpaper-dark.png) | ![Light](assets/previews/02-wallpaper-light.png) |

| SDDM | Boot Splash | KSplash |
| :---: | :---: | :---: |
| ![SDDM](assets/previews/03-sddm-login.png) | ![Boot Splash](assets/previews/04-boot-splash.png) | ![KSplash](assets/previews/06-ksplash.png) |

## Install

```bash
./install-aether-mist.sh --desktop          # Dark (default)
./install-aether-mist.sh --desktop --light  # Light
./install-aether-mist.sh --all              # Includes SDDM & Plymouth (sudo)
./install-aether-mist.sh --uninstall
```

## Tweak

- **Wallpaper & Dark/Light**: right-click desktop → *Configure Desktop and Wallpaper*
- **Logo**: `python3 scripts/set-logo.py /path/to/logo.png`
- **SDDM**: `Aether-Mist-SDDM/theme.conf`
- **Layout**: Global Theme includes a floating top bar, bottom dock, and left window buttons (`XIA`)

[Mohamed Alzarzour](https://www.moha5o.me) · [MIT](LICENSE)
