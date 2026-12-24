#!/bin/sh
# Regenerates the ICO/PNG application icons from Resources/logo.svg.
# Needs Inkscape and ImageMagick. Note: smaller ICO frames MUST be DIB/BMP
# (not PNG), because LCL TIcon detects PNG frames only for 256x256 entries.
set -e
cd "$(dirname "$0")/.."
inkscape Resources/logo.svg --export-type=png --export-filename=Resources/lazdfend-1024.png --export-width=1024
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "Resources/icons/hicolor/${s}x${s}/apps"
  magick Resources/lazdfend-1024.png -resize "${s}x${s}" \
    "Resources/icons/hicolor/${s}x${s}/apps/lazdfend.png"
done
magick Resources/icons/hicolor/16x16/apps/lazdfend.png \
  Resources/icons/hicolor/24x24/apps/lazdfend.png \
  Resources/icons/hicolor/32x32/apps/lazdfend.png \
  Resources/icons/hicolor/48x48/apps/lazdfend.png \
  Resources/icons/hicolor/64x64/apps/lazdfend.png \
  Resources/icons/hicolor/128x128/apps/lazdfend.png \
  Resources/icons/hicolor/256x256/apps/lazdfend.png \
  Resources/LazDFend.ico
