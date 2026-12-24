#!/bin/bash
# Reconstructs the cross-win64/ folder for the Win64 build (lazbuild --build-mode=Win64):
# downloads Debian fp-units-win-*-3.2.2 packages into cross-win64/debs/ and extracts
# them into cross-win64/winx/. The folder is gitignored (~400MB) and kept locally
# in the repo (NOT in /tmp - it disappeared when tmp was cleaned).
#
# Unit paths are supplied in two places:
#  - LazDFend.lpi (Win64 build mode, OtherUnitFiles, without 'fv' - it conflicts
#    with the LCL menus/dialogs units)
#  - ~/.fpc.cfg (#ifdef WIN64 -Fu block, needed for lazbbuild package
#    rebuilds of LCL packages); it is made from system /etc/fpc.cfg plus the block:
#
#    cat /etc/fpc.cfg > ~/.fpc.cfg
#    { echo; echo '#ifdef WIN64';
#      for d in cross-win64/winx/usr/lib/x86_64-linux-gnu/fpc/3.2.2/units/x86_64-win64/*/; do
#        case "$d" in */fv/) continue;; esac
#        echo "-Fu$(pwd)/${d%/}"
#      done; echo '#endif'; } >> ~/.fpc.cfg
set -e
cd "$(dirname "$0")/.."
mkdir -p cross-win64/debs cross-win64/winx
cd cross-win64/debs
apt-get download \
  fp-units-win-base-3.2.2 fp-units-win-db-3.2.2 fp-units-win-fcl-3.2.2 \
  fp-units-win-fv-3.2.2 fp-units-win-gfx-3.2.2 fp-units-win-gtk2-3.2.2 \
  fp-units-win-math-3.2.2 fp-units-win-misc-3.2.2 \
  fp-units-win-multimedia-3.2.2 fp-units-win-net-3.2.2 \
  fp-units-win-rtl-3.2.2
cd ../..
for d in cross-win64/debs/*.deb; do
  dpkg-deb -x "$d" cross-win64/winx
done
echo "cross-win64/winx spreman:"
ls cross-win64/winx/usr/lib/x86_64-linux-gnu/fpc/3.2.2/units/x86_64-win64 | head -5
echo "(ne zaboravi ~/.fpc.cfg blok - vidi komentar na vrhu skripte)"
