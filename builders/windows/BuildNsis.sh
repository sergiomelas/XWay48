#!/usr/bin/env bash
#
# XWay48 — 64-bit Windows NSIS Installer Builder (Cross-built on Linux)
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
# Usage: XWAY48_NO_PROMPT=1 ./builders/windows/BuildNsis.sh
# Outputs: build/windows/XWay48-<ver>-Setup.exe

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$ROOT_DIR"

"$ROOT_DIR/builders/windows/BuildWin.sh"

VERSION="$(awk -F= '/^Version=/{print $2; exit}' VERSION | tr -d '[:space:]')"
OUT_DIR="$ROOT_DIR/build/windows"
ICO_FILE="$ROOT_DIR/builddir/windows/xway48.ico"
NSI_FILE="$ROOT_DIR/builddir/windows/xway48.nsi"
SETUP_EXE="$OUT_DIR/XWay48-${VERSION}-Setup.exe"

cat > "$NSI_FILE" <<EOF
!include "MUI2.nsh"
Name "XWay48 ${VERSION}"
OutFile "${SETUP_EXE}"
InstallDir "\$PROGRAMFILES64\\XWay48"
RequestExecutionLevel admin
SetCompressor zlib
!define MUI_ICON "${ICO_FILE}"
!define MUI_UNICON "${ICO_FILE}"

!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"

Function .onInit
  SetRegView 64
FunctionEnd

Function un.onInit
  SetRegView 64
FunctionEnd

Section "Install"
  SetOutPath "\$INSTDIR"
  File "${OUT_DIR}/xway48.exe"
  File "${ICO_FILE}"
  File "${ROOT_DIR}/VERSION"
  File "${ROOT_DIR}/COPYING"
  File "${ROOT_DIR}/Documentation/USER_GUIDE.md"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "DisplayName" "XWay48 ${VERSION}"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "DisplayVersion" "${VERSION}"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "Publisher" "Sergio Melas"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "InstallLocation" "\$INSTDIR"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "DisplayIcon" "\$INSTDIR\\xway48.exe,0"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48" "UninstallString" '"\$INSTDIR\\Uninstall.exe"'
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\App Paths\\xway48.exe" "" "\$INSTDIR\\xway48.exe"
  WriteRegStr HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\App Paths\\xway48.exe" "Path" "\$INSTDIR"
  CreateDirectory "\$SMPROGRAMS\\XWay48"
  CreateShortCut "\$SMPROGRAMS\\XWay48\\XWay48.lnk" "\$INSTDIR\\xway48.exe"
  CreateShortCut "\$SMPROGRAMS\\XWay48\\Uninstall XWay48.lnk" "\$INSTDIR\\Uninstall.exe"
  WriteUninstaller "\$INSTDIR\\Uninstall.exe"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, i 0, i 0)'
SectionEnd

Section "Uninstall"
  Delete "\$INSTDIR\\xway48.exe"
  Delete "\$INSTDIR\\xway48.ico"
  Delete "\$INSTDIR\\VERSION"
  Delete "\$INSTDIR\\COPYING"
  Delete "\$INSTDIR\\USER_GUIDE.md"
  Delete "\$INSTDIR\\Uninstall.exe"
  RMDir "\$INSTDIR"
  Delete "\$SMPROGRAMS\\XWay48\\XWay48.lnk"
  Delete "\$SMPROGRAMS\\XWay48\\Uninstall XWay48.lnk"
  RMDir "\$SMPROGRAMS\\XWay48"
  DeleteRegKey HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\Uninstall\\XWay48"
  DeleteRegKey HKLM "Software\\Microsoft\\Windows\\CurrentVersion\\App Paths\\xway48.exe"
  System::Call 'shell32::SHChangeNotify(i 0x08000000, i 0, i 0, i 0)'
SectionEnd
EOF

rm -f "$OUT_DIR"/XWay48-*-Setup.exe
makensis -V2 "$NSI_FILE"

echo "[OK] Windows NSIS installer created:"
ls -lh "$SETUP_EXE"
