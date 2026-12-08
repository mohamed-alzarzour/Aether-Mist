#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="desktop"
VARIANT="dark"

usage() {
    cat <<'EOF'
Usage: ./install-aether-mist.sh [OPTIONS]

Options:
  --desktop     Install & apply KDE Plasma 6 desktop components (default)
  --all         Install desktop suite + SDDM login & Plymouth boot splash (uses sudo)
  --dark        Apply Dark Twilight color scheme & wallpaper mode (default)
  --light       Apply Light Mist color scheme & wallpaper mode (desktop only)
  --uninstall   Remove Aether Mist packages and restore Breeze defaults
  -h, --help    Show this help message
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --desktop) MODE="desktop"; shift ;;
        --all) MODE="all"; shift ;;
        --dark) VARIANT="dark"; shift ;;
        --light) VARIANT="light"; shift ;;
        --uninstall) MODE="uninstall"; shift ;;
        -h|--help) usage; exit 0 ;;
        *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
    esac
done

if [[ "$MODE" == "uninstall" ]]; then
    rm -f "$HOME/.local/share/color-schemes/AetherMistDark.colors" "$HOME/.local/share/color-schemes/AetherMistLight.colors"
    rm -rf "$HOME/.local/share/aurorae/themes/Aether-Mist-Aurorae"
    rm -rf "$HOME/.local/share/plasma/desktoptheme/Aether-Mist"
    rm -rf "$HOME/.local/share/icons/Aether-Mist-Icons"
    rm -rf "$HOME/.local/share/icons/Aether-Mist-Cursors" "$HOME/.icons/Aether-Mist-Cursors"
    kpackagetool6 -t Plasma/Wallpaper -r "Aether-Mist-Wallpaper" 2>/dev/null || true
    kpackagetool6 -t Plasma/LookAndFeel -r "Aether-Mist-Global" 2>/dev/null || true
    rm -f "$HOME/.cache/plasma_theme_Aether-Mist"*.kcache "$HOME/.cache/icon-cache.kcache"
    rm -rf "$HOME/.cache/plasmashell/qmlcache"
    plasma-apply-colorscheme BreezeDark >/dev/null 2>&1 || true
    plasma-apply-desktoptheme breeze-dark >/dev/null 2>&1 || true
    plasma-apply-cursortheme breeze_cursors >/dev/null 2>&1 || true
    /usr/lib/x86_64-linux-gnu/libexec/plasma-changeicons breeze-dark >/dev/null 2>&1 || true
    /usr/lib/x86_64-linux-gnu/libexec/plasma-apply-aurorae Breeze >/dev/null 2>&1 || true
    kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Theme "org.kde.breeze.desktop" 2>/dev/null || true
    qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
    echo "Aether Mist desktop components removed."
    exit 0
fi

mkdir -p "$HOME/.local/share/color-schemes"
cp "$ROOT_DIR/Aether-Mist-Colors/AetherMistDark.colors" "$HOME/.local/share/color-schemes/"
cp "$ROOT_DIR/Aether-Mist-Colors/AetherMistLight.colors" "$HOME/.local/share/color-schemes/"

mkdir -p "$HOME/.local/share/aurorae/themes"
rm -rf "$HOME/.local/share/aurorae/themes/Aether-Mist-Aurorae"
cp -r "$ROOT_DIR/Aether-Mist-Aurorae" "$HOME/.local/share/aurorae/themes/Aether-Mist-Aurorae"

mkdir -p "$HOME/.local/share/plasma/desktoptheme"
rm -rf "$HOME/.local/share/plasma/desktoptheme/Aether-Mist"
cp -r "$ROOT_DIR/Aether-Mist-Plasma" "$HOME/.local/share/plasma/desktoptheme/Aether-Mist"

mkdir -p "$HOME/.local/share/icons"
rm -rf "$HOME/.local/share/icons/Aether-Mist-Icons" "$HOME/.local/share/icons/Aether-Mist-Cursors"
cp -r "$ROOT_DIR/Aether-Mist-Icons" "$HOME/.local/share/icons/Aether-Mist-Icons"
cp -r "$ROOT_DIR/Aether-Mist-Cursors" "$HOME/.local/share/icons/Aether-Mist-Cursors"
mkdir -p "$HOME/.icons"
rm -rf "$HOME/.icons/Aether-Mist-Cursors"
ln -s "$HOME/.local/share/icons/Aether-Mist-Cursors" "$HOME/.icons/Aether-Mist-Cursors"

if kpackagetool6 -t Plasma/Wallpaper --list 2>/dev/null | grep -qx "Aether-Mist-Wallpaper"; then
    kpackagetool6 -t Plasma/Wallpaper -u "$ROOT_DIR/Aether-Mist-Wallpaper"
else
    kpackagetool6 -t Plasma/Wallpaper -i "$ROOT_DIR/Aether-Mist-Wallpaper"
fi

if kpackagetool6 -t Plasma/LookAndFeel --list 2>/dev/null | grep -qx "Aether-Mist-Global"; then
    kpackagetool6 -t Plasma/LookAndFeel -u "$ROOT_DIR/Aether-Mist-Global"
else
    kpackagetool6 -t Plasma/LookAndFeel -i "$ROOT_DIR/Aether-Mist-Global"
fi

rm -f "$HOME/.cache/plasma_theme_Aether-Mist"*.kcache "$HOME/.cache/icon-cache.kcache"
rm -rf "$HOME/.cache/plasmashell/qmlcache"

if [[ "$VARIANT" == "light" ]]; then
    plasma-apply-colorscheme AetherMistLight
else
    plasma-apply-colorscheme AetherMistDark
fi

plasma-apply-desktoptheme Aether-Mist
plasma-apply-cursortheme Aether-Mist-Cursors
/usr/lib/x86_64-linux-gnu/libexec/plasma-changeicons Aether-Mist-Icons
kwriteconfig6 --file "$HOME/.config/kwinrc" --group org.kde.kdecoration2 --key library "org.kde.kwin.aurorae.v2"
/usr/lib/x86_64-linux-gnu/libexec/plasma-apply-aurorae __aurorae__svg__Aether-Mist-Aurorae
kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Engine "KSplashQML"
kwriteconfig6 --file "$HOME/.config/ksplashrc" --group KSplash --key Theme "Aether-Mist-Global"
qdbus6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
kbuildsycoca6 --noincremental 2>/dev/null || true
systemctl --user restart plasma-plasmashell.service 2>/dev/null || true

if [[ "$MODE" == "all" ]]; then
    sudo rm -rf /usr/share/sddm/themes/Aether-Mist-SDDM
    sudo cp -r "$ROOT_DIR/Aether-Mist-SDDM" /usr/share/sddm/themes/Aether-Mist-SDDM
    sudo mkdir -p /etc/sddm.conf.d
    printf '[Theme]\nCurrent=Aether-Mist-SDDM\nCursorTheme=Aether-Mist-Cursors\n' | sudo tee /etc/sddm.conf.d/aether-mist.conf >/dev/null

    sudo rm -rf /usr/share/plymouth/themes/Aether-Mist-Boot-Splash
    sudo cp -r "$ROOT_DIR/Aether-Mist-Boot-Splash" /usr/share/plymouth/themes/Aether-Mist-Boot-Splash
    sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth default.plymouth \
        /usr/share/plymouth/themes/Aether-Mist-Boot-Splash/Aether-Mist-Boot-Splash.plymouth 150
    sudo update-alternatives --set default.plymouth \
        /usr/share/plymouth/themes/Aether-Mist-Boot-Splash/Aether-Mist-Boot-Splash.plymouth
    sudo update-initramfs -u
fi

echo "Aether Mist ($MODE / $VARIANT) installed."
