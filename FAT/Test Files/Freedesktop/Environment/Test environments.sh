#!/bin/sh
#
#  XWay48 — FAT Environment & Fault-Tolerance Tester (Linux & FreeBSD)
#  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
#  Safely backs up ~/.config/xway48/settings.ini, applies a test profile
#  (Corrupted, EmptyProfile, FramelessProfile), and restores on demand.
#
#  Usage:
#    ./Test environments.sh <Corrupted|InvalidTypesAndRanges|EmptyProfile|FramelessProfile|restore>
#

set -eu

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CFG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/xway48"
CFG_FILE="${CFG_DIR}/settings.ini"
BACKUP_FILE="${CFG_DIR}/settings.ini.fat_backup"

PROFILE="${1:-}"
if [ -z "$PROFILE" ]; then
  echo "Usage: $0 <Corrupted|InvalidTypesAndRanges|EmptyProfile|FramelessProfile|restore>"
  exit 1
fi

mkdir -p "$CFG_DIR"

if [ "$PROFILE" = "restore" ]; then
  if [ -f "$BACKUP_FILE" ]; then
    mv -f "$BACKUP_FILE" "$CFG_FILE"
    echo "[OK] Restored original settings.ini from ${BACKUP_FILE}."
  else
    echo "[INFO] No backup found at ${BACKUP_FILE}."
  fi
  exit 0
fi

SRC_INI="${SCRIPT_DIR}/${PROFILE}/settings.ini"
if [ ! -f "$SRC_INI" ]; then
  echo "ERROR: Profile '${PROFILE}' not found (${SRC_INI})." >&2
  exit 1
fi

if [ -f "$CFG_FILE" ] && [ ! -f "$BACKUP_FILE" ]; then
  cp -p "$CFG_FILE" "$BACKUP_FILE"
  echo "[BACKUP] Saved original settings.ini -> ${BACKUP_FILE}"
fi

cp -f "$SRC_INI" "$CFG_FILE"
echo "[OK] Applied FAT environment profile '${PROFILE}' to ${CFG_FILE}."
echo "     Launch xway48, verify safe RAM defaults, and confirm faulty file stays untouched on disk."
echo "     When finished, run: $0 restore"
