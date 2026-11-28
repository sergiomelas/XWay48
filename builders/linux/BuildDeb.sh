#!/usr/bin/env bash
#
# XWay48 — Debian/Ubuntu .deb Package Builder
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# Usage: XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh
# Outputs: build/linux/xway48_<ver>_amd64.deb

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

"$ROOT_DIR/builders/linux/BuildBin.sh"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
ARCH="$(dpkg --print-architecture 2>/dev/null || echo amd64)"
OUT_DIR="$ROOT_DIR/build/linux"
STAGE_DIR="$ROOT_DIR/build/.staging_deb"
DEB_PATH="$OUT_DIR/xway48_${VERSION}_${ARCH}.deb"

rm -rf "$STAGE_DIR"
mkdir -p \
  "$STAGE_DIR/DEBIAN" \
  "$STAGE_DIR/usr/bin" \
  "$STAGE_DIR/usr/share/applications" \
  "$STAGE_DIR/usr/share/icons/hicolor/scalable/apps" \
  "$STAGE_DIR/usr/share/doc/xway48"

install -m 0755 "$OUT_DIR/xway48"   "$STAGE_DIR/usr/bin/xway48"
install -m 0755 "$OUT_DIR/dump2rom" "$STAGE_DIR/usr/bin/xway48-dump2rom"
install -m 0755 "$OUT_DIR/mkcard"   "$STAGE_DIR/usr/bin/xway48-mkcard"
install -m 0755 "$OUT_DIR/checkrom" "$STAGE_DIR/usr/bin/xway48-checkrom"
install -m 0644 "$ROOT_DIR/data/xway48.desktop" "$STAGE_DIR/usr/share/applications/xway48.desktop"
install -m 0644 "$ROOT_DIR/data/xway48.svg" "$STAGE_DIR/usr/share/icons/hicolor/scalable/apps/xway48.svg"
install -m 0644 "$ROOT_DIR/Documentation/USER_GUIDE.md" "$STAGE_DIR/usr/share/doc/xway48/USER_GUIDE.md"
install -m 0644 "$ROOT_DIR/VERSION" "$STAGE_DIR/usr/share/doc/xway48/VERSION"
install -m 0644 "$ROOT_DIR/COPYING" "$STAGE_DIR/usr/share/doc/xway48/copyright"

cat > "$STAGE_DIR/DEBIAN/control" <<EOF
Package: xway48
Version: ${VERSION}
Section: math
Priority: optional
Architecture: ${ARCH}
Depends: libgtk-3-0t64 | libgtk-3-0, libcairo2, libpango-1.0-0, libpangocairo-1.0-0, libpulse0
Maintainer: Sergio Melas <sergiomelas@gmail.com>
Description: Native Wayland HP 48SX / HP 48GX Saturn Calculator Emulator
 XWay48 is a clean native Wayland port of the classic x48 HP 48 Saturn
 calculator emulator, built on GTK3 + Cairo with a decoupled 3-Zone HAL,
 full 49-button SX/GX faceplates, HiDPI scaling, PipeWire/PulseAudio beeper,
 and non-destructive read-only migration from legacy ~/.hp48.
EOF

cat > "$STAGE_DIR/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if command -v update-desktop-database >/dev/null 2>&1; then
  update-desktop-database -q /usr/share/applications || true
fi
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
  gtk-update-icon-cache -q -t -f /usr/share/icons/hicolor || true
fi
EOF
chmod 0755 "$STAGE_DIR/DEBIAN/postinst"

rm -f "$OUT_DIR"/xway48_*_"${ARCH}".deb
dpkg-deb --root-owner-group --build "$STAGE_DIR" "$DEB_PATH"
rm -rf "$STAGE_DIR"

echo "[OK] Debian package created: $DEB_PATH"
ls -lh "$DEB_PATH"
