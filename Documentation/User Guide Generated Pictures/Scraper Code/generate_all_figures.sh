#!/usr/bin/env sh
# XWay48 — Reproducible Headless User Guide Screenshot Generator
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Usage:
#   ./generate_all_figures.sh [SX_ROM_PATH] [GX_ROM_PATH]
#
# Prerequisites:
#   1. Run a standard Linux build first (`./builders/linux/BuildBin.sh`) so
#      `builddir/config.h` and `builddir/libx48core.a.p/*.o` exist.
#   2. Supply your own HP 48SX (`sxrom-j`) and HP 48GX (`gxrom-r`) ROM images.
#   3. Python 3 with Pillow (`python3-pil`).

set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
OUT_DIR="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/../../.." && pwd)"

SX_ROM="${1:-$HOME/.local/share/xway48/roms/sxrom-j}"
GX_ROM="${2:-$HOME/.local/share/xway48/roms/gxrom-r}"

if [ ! -f "$SX_ROM" ] || [ ! -f "$GX_ROM" ]; then
    echo "Error: Both SX and GX ROM images are required." >&2
    echo "  SX ROM checked: $SX_ROM" >&2
    echo "  GX ROM checked: $GX_ROM" >&2
    exit 1
fi

if [ ! -f "$REPO_ROOT/builddir/config.h" ]; then
    echo "Error: builddir/config.h missing. Run ./builders/linux/BuildBin.sh first." >&2
    exit 1
fi

TMP_BASE="/tmp/xway48_doc_gen"
RAW_DIR="$TMP_BASE/raw"
BIN="$TMP_BASE/doc_capturer"

rm -rf "$TMP_BASE"
mkdir -p "$RAW_DIR"
for i in 1 2 3 4 5 6; do
    mkdir -p "$TMP_BASE/home_$i" "$TMP_BASE/rt_$i"
done

echo "[1/3] Compiling headless Saturn harness against libx48core..."
cc -O2 \
    -I"$REPO_ROOT/builddir" \
    -I"$REPO_ROOT/src" \
    -I"$REPO_ROOT/src/core" \
    -I"$REPO_ROOT/hal/Interfaces" \
    "$SCRIPT_DIR/doc_capturer.c" \
    "$REPO_ROOT/src/main_xway48.c" \
    "$REPO_ROOT/hal/Linux/runtime_linux.c" \
    "$REPO_ROOT"/builddir/libx48core.a.p/*.o \
    -lm -o "$BIN"

echo "[2/3] Running 6 isolated parallel headless Saturn workers (SX parts 1-4, GX parts 5-6)..."
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=1 XDG_RUNTIME_DIR="$TMP_BASE/rt_1" "$BIN" --home "$TMP_BASE/home_1" --initialize --rom "$SX_ROM" &
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=2 XDG_RUNTIME_DIR="$TMP_BASE/rt_2" "$BIN" --home "$TMP_BASE/home_2" --initialize --rom "$SX_ROM" &
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=3 XDG_RUNTIME_DIR="$TMP_BASE/rt_3" "$BIN" --home "$TMP_BASE/home_3" --initialize --rom "$SX_ROM" &
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=4 XDG_RUNTIME_DIR="$TMP_BASE/rt_4" "$BIN" --home "$TMP_BASE/home_4" --initialize --rom "$SX_ROM" &
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=5 XDG_RUNTIME_DIR="$TMP_BASE/rt_5" "$BIN" --home "$TMP_BASE/home_5" --initialize --rom "$GX_ROM" &
XWAY48_RAW_DIR="$RAW_DIR" XWAY48_CAP_PART=6 XDG_RUNTIME_DIR="$TMP_BASE/rt_6" "$BIN" --home "$TMP_BASE/home_6" --initialize --rom "$GX_ROM" &
wait

echo "[3/3] Rendering 4x nearest-neighbor PNGs into $OUT_DIR..."
python3 "$SCRIPT_DIR/render_lcd_pngs.py" "$RAW_DIR" "$OUT_DIR"
rm -rf "$TMP_BASE"
echo "[OK] All headless User Guide figures regenerated cleanly."
