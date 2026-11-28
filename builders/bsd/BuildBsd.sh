#!/bin/sh
#
# XWay48 — Native FreeBSD Binary Builder & HAL Purity Firewall
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# POSIX /bin/sh — Run natively on FreeBSD 14.x / 15.x / GhostBSD
# Usage: ./builders/bsd/BuildBsd.sh
# Outputs: build/bsd/{xway48,dump2rom,mkcard,checkrom}

set -eu

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
OUT_DIR="$ROOT_DIR/build/bsd"
OBJ_DIR="$ROOT_DIR/builddir/bsd"
PKGCFG="$(command -v pkgconf || command -v pkg-config)"

echo "================================================================"
echo " XWay48 FreeBSD Native Build (v${VERSION})"
echo "================================================================"

echo "[Firewall] Running 6-Gate 3-Zone HAL Purity Firewall (FreeBSD)..."


# Gate 1: Zero X11 headers anywhere in Zone 1, Zone 2, Zone 3A, or Zone 3C
if grep -rn '#include.*<X11/' src/core/ hal/Interfaces/ src/frontend/gtk3/ hal/BSD/ \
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

# Gate 4: Zero OS conditionals/drivers in Zone 3A & FreeBSD Kernel Purity in Zone 3C (hal/BSD/)
if grep -rnE '#ifdef[[:space:]]+_WIN32|#ifdef[[:space:]]+__FreeBSD__|hal/Linux|hal/BSD|hal/Windows|<pulse/|<sys/soundcard\.h>|<windows\.h>' \
    src/frontend/gtk3/; then
  echo "FIREWALL FAIL (Gate 4): OS conditional or driver leak in Zone 3A!" >&2
  exit 1
fi
if grep -rnE 'hal/Linux|hal/Windows|<pulse/|<windows\.h>|<linux/|/proc/|/sys/|ptsname_r\(|<gtk/|<gdk/|<cairo' hal/BSD/; then
  echo "FIREWALL FAIL (Gate 4): Cross-OS, GUI, or Linux-only kernel leak in Zone 3C (hal/BSD/)!" >&2
  exit 1
fi
echo "[Firewall] Gates 1-4 GREEN (Zone 1, Zone 2, Zone 3A & Zone 3C FreeBSD pure)"

mkdir -p "$OBJ_DIR" "$OUT_DIR"

VER_MAJ="$(printf '%s' "$VERSION" | cut -d. -f1)"
VER_MIN="$(printf '%s' "$VERSION" | cut -d. -f2)"
VER_PAT="$(printf '%s' "$VERSION" | cut -d. -f3)"

# Generate FreeBSD config.h in scratch dir
cat > "$OBJ_DIR/config.h" <<EOF
#define VERSION_MAJOR ${VER_MAJ:-0}
#define VERSION_MINOR ${VER_MIN:-0}
#define PATCHLEVEL ${VER_PAT:-0}
#define COMPILE_VERSION 1
#define COMPILE_TIME "2026-11-28"
#define COMPILE_BY "Sergio Melas"
#define HAVE_STDINT_H 1
#define HAVE_UNISTD_H 1
#define HAVE_FCNTL_H 1
#define HAVE_TERMIOS_H 1
#define HAVE_SYS_TIME_H 1
#define HAVE_SYS_IOCTL_H 1
#define HAVE_STRING_H 1
#define HAVE_STDLIB_H 1
#define HAVE_MEMORY_H 1
#define HAVE_GETTIMEOFDAY 1
#define HAVE_STRDUP 1
#define HAVE_STRRCHR 1
#define HAVE_MEMSET 1
#define HAVE_MKDIR 1
#define HAVE_SELECT 1
#define HAVE_UNAME 1
#define SYSV_TIME 1
EOF

CORE_CFLAGS="-std=gnu11 -O2 -Wall -Wextra \
  -Wno-unused-parameter -Wno-sign-compare -Wno-implicit-fallthrough \
  -Wno-unused-but-set-variable -Wno-unused-function \
  -I$OBJ_DIR -Isrc -Isrc/core -Ihal/Interfaces"

GTK_CFLAGS="$($PKGCFG --cflags gtk+-3.0 cairo pangocairo)"
GTK_LIBS="$($PKGCFG --libs gtk+-3.0 cairo pangocairo)"

echo "[1/3] Compiling Zone 1 Saturn Core (libx48core.a)..."
CORE_OBJS=""
for src in \
  src/actions.c src/debugger.c src/device.c src/disasm.c src/emulate.c \
  src/errors.c src/init.c src/memory.c src/register.c src/romio.c \
  src/rpl.c src/timer.c \
  src/core/lcd_core.c src/core/cli_options.c src/core/core_input.c src/core/config_paths.c
do
  obj="$OBJ_DIR/$(echo "$src" | tr '/' '_').o"
  cc $CORE_CFLAGS -c "$src" -o "$obj"
  CORE_OBJS="$CORE_OBJS $obj"
done
ar rcs "$OBJ_DIR/libx48core.a" $CORE_OBJS

echo "[2/3] Compiling Zone 3A Shared Vala GTK3 UI + Zone 3C FreeBSD Drivers..."
if command -v python3 >/dev/null 2>&1 && [ -f "$ROOT_DIR/po/generate_translations.py" ] && command -v xgettext >/dev/null 2>&1; then
  python3 "$ROOT_DIR/po/generate_translations.py"
fi
rm -rf "$OBJ_DIR/locale" "$OBJ_DIR/locale_entries.xml"
touch "$OBJ_DIR/locale_entries.xml"
EMBEDDED_LANGS=""
for po in "$ROOT_DIR"/po/*.po; do
  [ -f "$po" ] || continue
  lang="$(basename "$po" .po)"
  mkdir -p "$OBJ_DIR/locale/${lang}"
  msgfmt "$po" -o "$OBJ_DIR/locale/${lang}/xway48.mo"
  if [ -z "$EMBEDDED_LANGS" ]; then
    EMBEDDED_LANGS="${lang}"
  else
    EMBEDDED_LANGS="${EMBEDDED_LANGS}:${lang}"
  fi
  printf '    <file compressed="true">locale/%s/xway48.mo</file>\n' "$lang" >> "$OBJ_DIR/locale_entries.xml"
done
echo "[i18n] Encoded binary languages: ${EMBEDDED_LANGS}"
awk -v f="$OBJ_DIR/locale_entries.xml" '
  /<gresource prefix="\/io\/github\/sergiomelas\/xway48">/ {
    print
    while ((getline line < f) > 0) print line
    close(f)
    next
  }
  { print }
' "$ROOT_DIR/data/xway48.gresource.xml" > "$OBJ_DIR/xway48.gresource.xml"
rm -f "$OBJ_DIR/locale_entries.xml"
glib-compile-resources --sourcedir="$ROOT_DIR/Documentation" --sourcedir="$ROOT_DIR" --sourcedir="$OBJ_DIR" \
  --target="$OBJ_DIR/xway48-resources.c" --generate-source \
  "$OBJ_DIR/xway48.gresource.xml"
rm -rf "$OBJ_DIR/locale"

mkdir -p "$OBJ_DIR/vala"
valac -C --directory "$OBJ_DIR/vala" --basedir . \
  --pkg=gtk+-3.0 --pkg=cairo --pkg=pangocairo \
  src/frontend/gtk3/vapi/x48_hal.vapi \
  src/frontend/gtk3/Settings.vala \
  src/frontend/gtk3/RomManager.vala \
  src/frontend/gtk3/AboutDialog.vala \
  src/frontend/gtk3/PreferencesDialog.vala \
  src/frontend/gtk3/UserGuide.vala \
  src/frontend/gtk3/EasterEgg.vala \
  src/frontend/gtk3/FaceplateView.vala \
  src/frontend/gtk3/XWay48Frontend.vala

VALA_CFLAGS="-std=gnu11 -O2 -I$OBJ_DIR -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 $GTK_CFLAGS"
VALA_OBJS=""
for vc in \
  "$OBJ_DIR/vala/src/frontend/gtk3/Settings.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/RomManager.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/AboutDialog.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/PreferencesDialog.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/UserGuide.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/EasterEgg.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/FaceplateView.c" \
  "$OBJ_DIR/vala/src/frontend/gtk3/XWay48Frontend.c"
do
  vobj="$OBJ_DIR/vala_$(basename "$vc" .c).o"
  cc $VALA_CFLAGS -w -c "$vc" -o "$vobj"
  VALA_OBJS="$VALA_OBJS $vobj"
done

cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c src/main_xway48.c -o "$OBJ_DIR/main_xway48.o"
cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c src/frontend/gtk3/x48_faceplate_data.c -o "$OBJ_DIR/x48_faceplate_data.o"
cc -std=gnu11 -O2 -Wall -Wextra -DXWAY48_EMBEDDED_LANGS="\"${EMBEDDED_LANGS}\"" \
  -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c src/frontend/gtk3/x48_i18n.c -o "$OBJ_DIR/x48_i18n.o"
cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c "$OBJ_DIR/xway48-resources.c" -o "$OBJ_DIR/xway48-resources.o"
cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c hal/BSD/audio_bsd.c -o "$OBJ_DIR/audio_bsd.o"
cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c hal/BSD/serial_bsd.c -o "$OBJ_DIR/serial_bsd.o"
cc -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c hal/BSD/runtime_bsd.c -o "$OBJ_DIR/runtime_bsd.o"

cc -o "$OUT_DIR/xway48" \
  "$OBJ_DIR/main_xway48.o" "$OBJ_DIR/x48_faceplate_data.o" "$OBJ_DIR/x48_i18n.o" "$OBJ_DIR/xway48-resources.o" $VALA_OBJS \
  "$OBJ_DIR/audio_bsd.o" "$OBJ_DIR/serial_bsd.o" "$OBJ_DIR/runtime_bsd.o" \
  "$OBJ_DIR/libx48core.a" $GTK_LIBS -lpthread -lm

echo "[3/3] Compiling Standalone CLI Tools..."
cc $CORE_CFLAGS src/dump2rom.c -o "$OUT_DIR/dump2rom"
cc $CORE_CFLAGS src/mkcard.c   -o "$OUT_DIR/mkcard"
cc $CORE_CFLAGS src/checkrom.c src/romio.c -o "$OUT_DIR/checkrom"
chmod 0755 "$OUT_DIR/xway48" "$OUT_DIR/dump2rom" "$OUT_DIR/mkcard" "$OUT_DIR/checkrom"

# Gate 5: Zero direct libX11 / libXext linkage
if readelf -d "$OUT_DIR/xway48" | grep -E 'NEEDED.*libX11|NEEDED.*libXext'; then
  echo "FIREWALL FAIL (Gate 5): Direct X11 linkage detected!" >&2
  exit 1
fi
echo "[Firewall] Gate 5 GREEN (0 libX11 / libXext direct linkage)"

echo "[OK] FreeBSD binaries ready in build/bsd/:"
ls -lh "$OUT_DIR/xway48" "$OUT_DIR/dump2rom" "$OUT_DIR/mkcard" "$OUT_DIR/checkrom"
