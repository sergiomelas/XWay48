#!/usr/bin/env bash
#
# XWay48 — Fedora/openSUSE .rpm Package Builder
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# Usage: XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh
# Outputs: build/linux/xway48-<ver>-1.x86_64.rpm

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

if ! command -v rpmbuild >/dev/null 2>&1; then
  echo "[SKIP] rpmbuild not found on host; install 'rpm' package to build .rpm" >&2
  exit 1
fi

"$ROOT_DIR/builders/linux/BuildBin.sh"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
ARCH="$(uname -m)"
OUT_DIR="$ROOT_DIR/build/linux"
RPM_TOP="$ROOT_DIR/build/rpmbuild"

rm -rf "$RPM_TOP"
mkdir -p "$RPM_TOP"/{BUILD,RPMS,SOURCES,SPECS,SRPMS}

cat > "$RPM_TOP/SPECS/xway48.spec" <<EOF
Name:           xway48
Version:        ${VERSION}
Release:        1
Summary:        Native Wayland HP 48SX / HP 48GX Saturn Calculator Emulator
License:        GPLv2+
Requires:       gtk3, cairo, pango, pulseaudio-libs

%define _build_id_links none

%description
XWay48 is a clean native Wayland port of the classic x48 HP 48 Saturn
calculator emulator, built on GTK3 + Cairo with a decoupled 3-Zone HAL,
full 49-button SX/GX faceplates, HiDPI scaling, and PipeWire/PulseAudio beeper.

%install
mkdir -p %{buildroot}/usr/bin
mkdir -p %{buildroot}/usr/share/applications
mkdir -p %{buildroot}/usr/share/icons/hicolor/scalable/apps
mkdir -p %{buildroot}/usr/share/doc/xway48
install -m 0755 "${OUT_DIR}/xway48"   %{buildroot}/usr/bin/xway48
install -m 0755 "${OUT_DIR}/dump2rom" %{buildroot}/usr/bin/xway48-dump2rom
install -m 0755 "${OUT_DIR}/mkcard"   %{buildroot}/usr/bin/xway48-mkcard
install -m 0755 "${OUT_DIR}/checkrom" %{buildroot}/usr/bin/xway48-checkrom
install -m 0644 "${ROOT_DIR}/data/xway48.desktop" %{buildroot}/usr/share/applications/xway48.desktop
install -m 0644 "${ROOT_DIR}/data/xway48.svg" %{buildroot}/usr/share/icons/hicolor/scalable/apps/xway48.svg
install -m 0644 "${ROOT_DIR}/Documentation/USER_GUIDE.md" %{buildroot}/usr/share/doc/xway48/USER_GUIDE.md
install -m 0644 "${ROOT_DIR}/VERSION" %{buildroot}/usr/share/doc/xway48/VERSION
install -m 0644 "${ROOT_DIR}/COPYING" %{buildroot}/usr/share/doc/xway48/COPYING

%files
/usr/bin/xway48
/usr/bin/xway48-dump2rom
/usr/bin/xway48-mkcard
/usr/bin/xway48-checkrom
/usr/share/applications/xway48.desktop
/usr/share/icons/hicolor/scalable/apps/xway48.svg
/usr/share/doc/xway48/USER_GUIDE.md
/usr/share/doc/xway48/VERSION
/usr/share/doc/xway48/COPYING
EOF

rpmbuild --define "_topdir ${RPM_TOP}" -bb "$RPM_TOP/SPECS/xway48.spec"

rm -f "$OUT_DIR"/xway48-*-1."${ARCH}".rpm
cp -f "$RPM_TOP/RPMS/${ARCH}/xway48-${VERSION}-1.${ARCH}.rpm" "$OUT_DIR/"
rm -rf "$RPM_TOP"

echo "[OK] RPM package created: $OUT_DIR/xway48-${VERSION}-1.${ARCH}.rpm"
ls -lh "$OUT_DIR/xway48-${VERSION}-1.${ARCH}.rpm"
