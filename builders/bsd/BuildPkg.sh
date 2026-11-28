#!/bin/sh
#
# XWay48 — Native FreeBSD pkg(8) Archive Builder
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# POSIX /bin/sh — Run natively on FreeBSD 14.x / 15.x / GhostBSD
# Usage: ./builders/bsd/BuildPkg.sh
# Outputs: build/bsd/xway48-<ver>.pkg

set -eu

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT_DIR"

"$ROOT_DIR/builders/bsd/BuildBsd.sh"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
OUT_DIR="$ROOT_DIR/build/bsd"
STAGE_DIR="$ROOT_DIR/build/.staging_pkg"
ABI="$(pkg config ABI)"

rm -rf "$STAGE_DIR"
mkdir -p \
  "$STAGE_DIR/usr/local/bin" \
  "$STAGE_DIR/usr/local/share/applications" \
  "$STAGE_DIR/usr/local/share/icons/hicolor/scalable/apps" \
  "$STAGE_DIR/usr/local/share/doc/xway48"

install -m 0755 "$OUT_DIR/xway48"   "$STAGE_DIR/usr/local/bin/xway48"
install -m 0755 "$OUT_DIR/dump2rom" "$STAGE_DIR/usr/local/bin/xway48-dump2rom"
install -m 0755 "$OUT_DIR/mkcard"   "$STAGE_DIR/usr/local/bin/xway48-mkcard"
install -m 0755 "$OUT_DIR/checkrom" "$STAGE_DIR/usr/local/bin/xway48-checkrom"
install -m 0644 "$ROOT_DIR/data/xway48.desktop" "$STAGE_DIR/usr/local/share/applications/xway48.desktop"
install -m 0644 "$ROOT_DIR/data/xway48.svg" "$STAGE_DIR/usr/local/share/icons/hicolor/scalable/apps/xway48.svg"
install -m 0644 "$ROOT_DIR/Documentation/USER_GUIDE.md" "$STAGE_DIR/usr/local/share/doc/xway48/USER_GUIDE.md"
install -m 0644 "$ROOT_DIR/VERSION" "$STAGE_DIR/usr/local/share/doc/xway48/VERSION"
install -m 0644 "$ROOT_DIR/COPYING" "$STAGE_DIR/usr/local/share/doc/xway48/COPYING"

cat > "$STAGE_DIR/+MANIFEST" <<EOF
name: xway48
version: "${VERSION}"
origin: math/xway48
comment: "Native Wayland HP 48SX / HP 48GX Saturn Calculator Emulator"
desc: "XWay48 is a native Wayland port of the classic x48 HP 48 Saturn calculator emulator using GTK3 + Cairo and native FreeBSD OSS audio."
maintainer: sergiomelas@gmail.com
www: https://github.com/sergiomelas
prefix: /usr/local
abi: "${ABI}"
deps: {
  gtk3: { origin: x11-toolkits/gtk3 }
  cairo: { origin: graphics/cairo }
  pango: { origin: x11-toolkits/pango }
}
files: {
  /usr/local/bin/xway48: "-"
  /usr/local/bin/xway48-dump2rom: "-"
  /usr/local/bin/xway48-mkcard: "-"
  /usr/local/bin/xway48-checkrom: "-"
  /usr/local/share/applications/xway48.desktop: "-"
  /usr/local/share/icons/hicolor/scalable/apps/xway48.svg: "-"
  /usr/local/share/doc/xway48/USER_GUIDE.md: "-"
  /usr/local/share/doc/xway48/VERSION: "-"
  /usr/local/share/doc/xway48/COPYING: "-"
}
EOF

rm -f "$OUT_DIR"/xway48-*.pkg
pkg create -m "$STAGE_DIR" -r "$STAGE_DIR" -o "$OUT_DIR"
rm -rf "$STAGE_DIR"

echo "[OK] FreeBSD package created:"
ls -lh "$OUT_DIR"/xway48-*.pkg
