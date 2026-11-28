#!/usr/bin/env bash
#
# XWay48 — Windows Zero-DLL Static Cross-Compiler (MinGW-w64 on Linux)
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# Usage: ./builders/windows/BuildWin.sh
# Outputs: build/windows/xway48.exe (Zero third-party DLLs — Evergreen OS DLLs only)

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
OUT_DIR="$ROOT_DIR/build/windows"
OBJ_DIR="$ROOT_DIR/builddir/windows"

# Locate static MinGW-w64 GTK3/Cairo/Pango sysroot
if [ -n "${XWAY48_WIN32_SYSROOT:-}" ] && [ -d "${XWAY48_WIN32_SYSROOT}/lib/pkgconfig" ]; then
  SYSROOT="$XWAY48_WIN32_SYSROOT"
elif [ -d "$ROOT_DIR/deps/win32/sysroot/lib/pkgconfig" ]; then
  SYSROOT="$ROOT_DIR/deps/win32/sysroot"
elif [ -d "$ROOT_DIR/../../WayPlank/WayPlank/deps/win32/sysroot/lib/pkgconfig" ]; then
  SYSROOT="$(cd "$ROOT_DIR/../../WayPlank/WayPlank/deps/win32/sysroot" && pwd)"
else
  echo "ERROR: Static Win32 GTK3 sysroot not found. Set XWAY48_WIN32_SYSROOT." >&2
  exit 1
fi

CC="x86_64-w64-mingw32-gcc"
CXX="x86_64-w64-mingw32-g++"
AR="x86_64-w64-mingw32-ar"
WINDRES="x86_64-w64-mingw32-windres"
OBJDUMP="x86_64-w64-mingw32-objdump"

export PKG_CONFIG_SYSROOT_DIR=""
export PKG_CONFIG_LIBDIR="$SYSROOT/lib/pkgconfig:$SYSROOT/share/pkgconfig"
export PKG_CONFIG_PATH="$PKG_CONFIG_LIBDIR"

echo "================================================================"
echo " XWay48 Windows Zero-DLL Cross-Build (v${VERSION})"
echo " Sysroot: $SYSROOT"
echo "================================================================"

echo "[Firewall] Running 6-Gate 3-Zone HAL Purity Firewall (Windows)..."


# Gate 1: Zero X11 headers anywhere in Zone 1, Zone 2, Zone 3A, or Zone 3D
if grep -rn '#include.*<X11/' src/core/ hal/Interfaces/ src/frontend/gtk3/ hal/Windows/ \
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

# Gate 4: Zero OS conditionals/drivers in Zone 3A & zero cross-OS leaks in Zone 3D (hal/Windows/)
if grep -rnE '#ifdef[[:space:]]+_WIN32|#ifdef[[:space:]]+__FreeBSD__|hal/Linux|hal/BSD|hal/Windows|<pulse/|<sys/soundcard\.h>|<windows\.h>' \
    src/frontend/gtk3/; then
  echo "FIREWALL FAIL (Gate 4): OS conditional or driver leak in Zone 3A!" >&2
  exit 1
fi
if grep -rnE 'hal/Linux|hal/BSD|<pulse/|<sys/soundcard\.h>|<termios\.h>|<gtk/|<gdk/|<cairo' hal/Windows/; then
  echo "FIREWALL FAIL (Gate 4): Cross-OS or GUI leak in Zone 3D (hal/Windows/)!" >&2
  exit 1
fi
echo "[Firewall] Gates 1-4 GREEN (Zone 1, Zone 2, Zone 3A & Zone 3D Windows pure)"

mkdir -p "$OBJ_DIR" "$OUT_DIR"

IFS='.' read -r _v1 _v2 _v3 _v4 _vrest <<< "${VERSION}.0.0.0"
VER_4="${_v1}.${_v2}.${_v3}.${_v4}"
VER_CSV="${_v1},${_v2},${_v3},${_v4}"

cat > "$OBJ_DIR/xway48_ver.h" <<EOF
#define XWAY48_VER_STR "${VERSION}\0"
#define XWAY48_VER_WSTR L"${VERSION}"
#define XWAY48_VER_CSV ${VER_CSV}
EOF

cat > "$OBJ_DIR/config.h" <<EOF
#define VERSION_MAJOR ${_v1:-0}
#define VERSION_MINOR ${_v2:-0}
#define PATCHLEVEL ${_v3:-0}
#define COMPILE_VERSION 1
#define COMPILE_TIME "2026-11-28"
#define COMPILE_BY "Sergio Melas"
#define HAVE_STDINT_H 1
#define HAVE_UNISTD_H 1
#define HAVE_FCNTL_H 1
#define HAVE_SYS_TIME_H 1
#define HAVE_STRING_H 1
#define HAVE_STDLIB_H 1
#define HAVE_MEMORY_H 1
#define HAVE_GETTIMEOFDAY 1
#define HAVE_STRDUP 1
#define HAVE_STRRCHR 1
#define HAVE_MEMSET 1
#define HAVE_MKDIR 1
#define SYSV_TIME 1
EOF

CORE_CFLAGS="-std=gnu11 -O2 -Wall -Wextra \
  -Wno-unused-parameter -Wno-sign-compare -Wno-implicit-fallthrough \
  -Wno-unused-but-set-variable -Wno-unused-function \
  -I$OBJ_DIR -Isrc -Isrc/core -Ihal/Interfaces"

GTK_CFLAGS="$(pkg-config --static --cflags gtk+-3.0 cairo pangocairo)"
GTK_LIBS="$(pkg-config --static --libs gtk+-3.0 cairo pangocairo)"

echo "[1/3] Cross-compiling Zone 1 Saturn Core (libx48core.a)..."
CORE_OBJS=""
for src in \
  src/actions.c src/debugger.c src/device.c src/disasm.c src/emulate.c \
  src/errors.c src/init.c src/memory.c src/register.c src/romio.c \
  src/rpl.c src/timer.c \
  src/core/lcd_core.c src/core/cli_options.c src/core/core_input.c src/core/config_paths.c
do
  obj="$OBJ_DIR/$(echo "$src" | tr '/' '_').o"
  $CC $CORE_CFLAGS -c "$src" -o "$obj"
  CORE_OBJS="$CORE_OBJS $obj"
done
$AR rcs "$OBJ_DIR/libx48core.a" $CORE_OBJS

echo "[2/3] Cross-compiling Zone 3A Shared Vala GTK3 UI + Zone 3D Windows Drivers..."
if command -v python3 >/dev/null 2>&1 && [ -f "$ROOT_DIR/po/generate_translations.py" ]; then
  python3 "$ROOT_DIR/po/generate_translations.py"
fi
rm -rf "$OBJ_DIR/locale"
EMBEDDED_LANGS=""
LOCALE_XML_ENTRIES=""
for po in "$ROOT_DIR"/po/*.po; do
  [ -f "$po" ] || continue
  lang="$(basename "$po" .po)"
  mkdir -p "$OBJ_DIR/locale/${lang}"
  msgfmt "$po" -o "$OBJ_DIR/locale/${lang}/xway48.mo"
  EMBEDDED_LANGS="${EMBEDDED_LANGS:+${EMBEDDED_LANGS}:}${lang}"
  LOCALE_XML_ENTRIES="${LOCALE_XML_ENTRIES}    <file compressed=\"true\">locale/${lang}/xway48.mo</file>\n"
done
echo "[i18n] Encoded binary languages: ${EMBEDDED_LANGS}"
awk -v entries="$LOCALE_XML_ENTRIES" '
  /<gresource prefix="\/io\/github\/sergiomelas\/xway48">/ { print; printf "%s", entries; next }
  { print }
' "$ROOT_DIR/data/xway48.gresource.xml" > "$OBJ_DIR/xway48.gresource.xml"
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
  $CC $VALA_CFLAGS -w -c "$vc" -o "$vobj"
  VALA_OBJS="$VALA_OBJS $vobj"
done

$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c src/main_xway48.c -o "$OBJ_DIR/main_xway48.o"
$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c src/frontend/gtk3/x48_faceplate_data.c -o "$OBJ_DIR/x48_faceplate_data.o"
$CC -std=gnu11 -O2 -Wall -Wextra -DXWAY48_EMBEDDED_LANGS="\"${EMBEDDED_LANGS}\"" \
  -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c src/frontend/gtk3/x48_i18n.c -o "$OBJ_DIR/x48_i18n.o"
$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -Isrc/frontend/gtk3 \
  $GTK_CFLAGS -c "$OBJ_DIR/xway48-resources.c" -o "$OBJ_DIR/xway48-resources.o"
$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c hal/Windows/audio_win32.c -o "$OBJ_DIR/audio_win32.o"
$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces \
  -c hal/Windows/serial_win32.c -o "$OBJ_DIR/serial_win32.o"
$CC -std=gnu11 -O2 -Wall -Wextra -I"$OBJ_DIR" -Isrc -Isrc/core -Ihal/Interfaces -I"$SYSROOT/include" \
  -c hal/Windows/runtime_win32.c -o "$OBJ_DIR/runtime_win32.o"

RES_OBJ=""
if command -v magick >/dev/null 2>&1 && command -v "$WINDRES" >/dev/null 2>&1; then
  magick -background none "$ROOT_DIR/data/xway48.svg" -define icon:auto-resize=256,128,64,48,32,24,16 "$OBJ_DIR/xway48.ico"
  sed "s/@XWAY48_VER_4@/${VER_4}/g" "$ROOT_DIR/hal/Windows/xway48.manifest" > "$OBJ_DIR/xway48.manifest"
  "$WINDRES" -I "$OBJ_DIR" -I "$ROOT_DIR/hal/Windows" \
    "$ROOT_DIR/hal/Windows/xway48.rc" -O coff -o "$OBJ_DIR/xway48_res.o"
  RES_OBJ="$OBJ_DIR/xway48_res.o"
fi

echo "[3/3] Linking Zero-DLL PE32+ Monolith (build/windows/xway48.exe)..."
$CXX -mwindows -static -static-libgcc -static-libstdc++ -Wl,--allow-multiple-definition \
  -o "$OUT_DIR/xway48.exe" \
  "$OBJ_DIR/main_xway48.o" "$OBJ_DIR/x48_faceplate_data.o" "$OBJ_DIR/x48_i18n.o" "$OBJ_DIR/xway48-resources.o" $VALA_OBJS $RES_OBJ \
  "$OBJ_DIR/audio_win32.o" "$OBJ_DIR/serial_win32.o" "$OBJ_DIR/runtime_win32.o" \
  "$OBJ_DIR/libx48core.a" \
  -Wl,--start-group $GTK_LIBS -lz -lintl -liconv -lwinhttp -lwinmm -lws2_32 -liphlpapi -ldnsapi -lole32 -loleaut32 -luuid -lcomdlg32 -lcomctl32 -lshell32 -lshlwapi -limm32 -lgdi32 -lmsimg32 -ldwmapi -luxtheme -lsetupapi -lhid -lusp10 -ladvapi32 -luser32 -lkernel32 -lm -Wl,--end-group

x86_64-w64-mingw32-strip "$OUT_DIR/xway48.exe"

echo "[Zero-DLL Gate] Inspecting PE32+ DLL imports..."
DLLS="$($OBJDUMP -p "$OUT_DIR/xway48.exe" | awk '/DLL Name:/{print toupper($3)}' | sort -u)"
echo "$DLLS"

ALLOWLIST="^((KERNEL32|ADVAPI32|USER32|IMM32|WINMM|GDI32|MSIMG32|SHELL32|SHLWAPI|COMCTL32|COMDLG32|OLE32|OLEAUT32|UUID|DWMAPI|UXTHEME|WS2_32|WINHTTP|IPHLPAPI|DNSAPI|SETUPAPI|HID|WTSAPI32|DXVA2|POWRPROF|USP10|MSVCRT|UCRTBASE|API-MS-WIN-.*|BCRYPT|CRYPT32|NTDLL|SHCORE|VERSION|DWRITE|OPENGL32|RPCRT4)\.DLL|WINSPOOL\.DRV)$"
BAD_DLLS="$(echo "$DLLS" | grep -Ev "$ALLOWLIST" || true)"
if [ -n "$BAD_DLLS" ]; then
  echo "ZERO-DLL GATE FAIL: Forbidden external DLL(s) detected:" >&2
  echo "$BAD_DLLS" >&2
  exit 1
fi

echo "[Firewall] Gate 6 GREEN — Evergreen stock Windows OS DLLs only!"
ls -lh "$OUT_DIR/xway48.exe"
