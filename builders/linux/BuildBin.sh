#!/usr/bin/env bash
#
# XWay48 — Linux Native Wayland Binary Builder & 6-Gate HAL Purity Firewall
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# Usage: ./builders/linux/BuildBin.sh
# Outputs: build/linux/{xway48,dump2rom,mkcard,checkrom}

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
OUT_DIR="$ROOT_DIR/build/linux"
MESON_DIR="$ROOT_DIR/builddir"

echo "================================================================"
echo " XWay48 Linux Native Build (v${VERSION})"
echo "================================================================"

echo "[Firewall] Running 6-Gate 3-Zone HAL Purity Firewall (Linux)..."


# Gate 1: Zero X11 headers anywhere in Zone 1, Zone 2, Zone 3A, or Zone 3B
if grep -rn '#include.*<X11/' src/core/ hal/Interfaces/ src/frontend/gtk3/ hal/Linux/ \
    src/actions.c src/debugger.c src/device.c src/disasm.c src/emulate.c \
    src/errors.c src/init.c src/memory.c src/register.c src/romio.c \
    src/rpl.c src/timer.c src/hp48_emu.h src/resources.h src/main_xway48.c; then
  echo "FIREWALL FAIL (Gate 1): X11 header detected!" >&2
  exit 1
fi

# Gate 2: Zero GUI/Wayland/Audio/OS-driver leaks in Zone 1 Core
if grep -rnE '#include.*(<gtk/|<gdk/|<cairo|<pango|<wayland|<pulse/|<sys/soundcard\.h>|<termios\.h>|<pwd\.h>|<windows\.h>)' \
    src/core/ \
    src/actions.c src/debugger.c src/device.c src/disasm.c src/emulate.c \
    src/errors.c src/init.c src/memory.c src/register.c src/romio.c \
    src/rpl.c src/timer.c src/hp48_emu.h src/resources.h src/main_xway48.c; then
  echo "FIREWALL FAIL (Gate 2): Toolkit/Audio/OS leak in Zone 1 Core!" >&2
  exit 1
fi

# Gate 3: Pure ISO C11 headers only in Zone 2 (hal/Interfaces/)
if grep -rn '#include' hal/Interfaces/ | grep -Ev '#include[[:space:]]+(<stdint\.h>|<stdbool\.h>|<stddef\.h>|"x48_[a-z_]+_hal\.h")'; then
  echo "FIREWALL FAIL (Gate 3): Non-ISO-C11 header in Zone 2 (hal/Interfaces/)!" >&2
  exit 1
fi

# Gate 4: Zero OS conditionals/drivers in Zone 3A & zero cross-OS leaks in Zone 3B (hal/Linux/)
if grep -rnE '#ifdef[[:space:]]+_WIN32|#ifdef[[:space:]]+__FreeBSD__|hal/Linux|hal/BSD|hal/Windows|<pulse/|<sys/soundcard\.h>|<windows\.h>' \
    src/frontend/gtk3/; then
  echo "FIREWALL FAIL (Gate 4): OS conditional or driver leak in Zone 3A!" >&2
  exit 1
fi
if grep -rnE 'hal/BSD|hal/Windows|<windows\.h>|<sys/soundcard\.h>|<gtk/|<gdk/|<cairo' hal/Linux/; then
  echo "FIREWALL FAIL (Gate 4): Cross-OS or GUI leak in Zone 3B (hal/Linux/)!" >&2
  exit 1
fi
echo "[Firewall] Gates 1-4 GREEN (Zone 1, Zone 2, Zone 3A & Zone 3B Linux pure)"

echo "[i18n] Generating and compiling embedded localization dictionaries..."
mkdir -p "$MESON_DIR"
if command -v python3 >/dev/null 2>&1 && [ -f "$ROOT_DIR/po/generate_translations.py" ]; then
  python3 "$ROOT_DIR/po/generate_translations.py"
fi
rm -rf "$MESON_DIR/locale"
EMBEDDED_LANGS=""
LOCALE_XML_ENTRIES=""
for po in "$ROOT_DIR"/po/*.po; do
  [ -f "$po" ] || continue
  lang="$(basename "$po" .po)"
  mkdir -p "$MESON_DIR/locale/${lang}"
  msgfmt "$po" -o "$MESON_DIR/locale/${lang}/xway48.mo"
  EMBEDDED_LANGS="${EMBEDDED_LANGS:+${EMBEDDED_LANGS}:}${lang}"
  LOCALE_XML_ENTRIES="${LOCALE_XML_ENTRIES}    <file compressed=\"true\">locale/${lang}/xway48.mo</file>\n"
done
echo "[i18n] Encoded binary languages: ${EMBEDDED_LANGS}"
awk -v entries="$LOCALE_XML_ENTRIES" '
  /<gresource prefix="\/io\/github\/sergiomelas\/xway48">/ { print; printf "%s", entries; next }
  { print }
' "$ROOT_DIR/data/xway48.gresource.xml" > "$MESON_DIR/xway48.gresource.xml"

# Build via Meson + Ninja in isolated scratch builddir/
if [ ! -f "$MESON_DIR/build.ninja" ]; then
  meson setup "$MESON_DIR" --buildtype=release -Dembedded_langs="$EMBEDDED_LANGS"
else
  meson configure "$MESON_DIR" --buildtype=release -Dembedded_langs="$EMBEDDED_LANGS" >/dev/null
fi

ninja -C "$MESON_DIR"

# Gate 5: Zero direct libX11 / libXext linkage
if readelf -d "$MESON_DIR/xway48" | grep -E 'NEEDED.*libX11|NEEDED.*libXext'; then
  echo "FIREWALL FAIL (Gate 5): Direct X11 library linkage detected!" >&2
  exit 1
fi
echo "[Firewall] Gate 5 GREEN (0 libX11 / libXext direct linkage)"

mkdir -p "$OUT_DIR"
cp -f "$MESON_DIR/xway48"   "$OUT_DIR/xway48"
cp -f "$MESON_DIR/dump2rom" "$OUT_DIR/dump2rom"
cp -f "$MESON_DIR/mkcard"   "$OUT_DIR/mkcard"
cp -f "$MESON_DIR/checkrom" "$OUT_DIR/checkrom"
chmod 0755 "$OUT_DIR/xway48" "$OUT_DIR/dump2rom" "$OUT_DIR/mkcard" "$OUT_DIR/checkrom"

echo "[OK] Built deliverables in build/linux/:"
ls -lh "$OUT_DIR/xway48" "$OUT_DIR/dump2rom" "$OUT_DIR/mkcard" "$OUT_DIR/checkrom"
