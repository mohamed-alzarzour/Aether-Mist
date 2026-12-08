#!/usr/bin/env python3
"""Update the emblem logo across SDDM, Boot Splash, KSplash, Wallpaper, Plasma start icon, and Icons."""
import base64
import os
import shutil
import sys
from PyQt6.QtCore import Qt
from PyQt6.QtGui import QGuiApplication, QImage


def main() -> int:
    if len(sys.argv) != 2:
        print("Usage: python3 scripts/set-logo.py /path/to/logo.png")
        return 1

    src = os.path.abspath(sys.argv[1])
    if not os.path.isfile(src):
        print(f"File not found: {src}")
        return 1

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    app = QGuiApplication([])
    img = QImage(src)
    if img.isNull():
        print(f"Could not read image: {src}")
        return 1

    scaled_512 = img.scaled(512, 512, Qt.AspectRatioMode.KeepAspectRatio, Qt.TransformationMode.SmoothTransformation)
    for rel in [
        "assets/aether-logo.png",
        "Aether-Mist-SDDM/assets/aether-logo.png",
        "Aether-Mist-Wallpaper/contents/assets/aether-logo.png",
        "Aether-Mist-Global/contents/splash/images/aether-logo.png",
    ]:
        scaled_512.save(os.path.join(root, rel), "PNG")

    scaled_240 = img.scaled(240, 240, Qt.AspectRatioMode.KeepAspectRatio, Qt.TransformationMode.SmoothTransformation)
    scaled_240.save(os.path.join(root, "Aether-Mist-Boot-Splash/emblem.png"), "PNG")

    b64 = base64.b64encode(open(os.path.join(root, "assets/aether-logo.png"), "rb").read()).decode("ascii")
    start_svg = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="64" height="64" viewBox="0 0 64 64">'
        f'<image x="2" y="2" width="60" height="60" preserveAspectRatio="xMidYMid meet" xlink:href="data:image/png;base64,{b64}"/></svg>\n'
    )
    for sn in ["start-here", "start-here-kde", "start-here-kubuntu", "distributor-logo", "distributor-logo-kubuntu"]:
        p = os.path.join(root, f"Aether-Mist-Icons/apps/scalable/{sn}.svg")
        with open(p, "w", encoding="utf-8") as f:
            f.write(start_svg)

    print("Updated logo across SDDM, Boot Splash, KSplash, Wallpaper, and Icons.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
