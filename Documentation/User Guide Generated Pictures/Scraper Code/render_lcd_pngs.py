#!/usr/bin/env python3
# XWay48 — Headless 131x64 LCD Framebuffer to 4x PNG Renderer
# Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
# SPDX-License-Identifier: GPL-2.0-or-later

import pathlib
import sys
from PIL import Image, ImageDraw

SCALE = 4
PAD_X = 16
PAD_TOP = 26
PAD_BOT = 14
W = 131 * SCALE + 2 * PAD_X
H = 64 * SCALE + PAD_TOP + PAD_BOT


def render_all(raw_dir: pathlib.Path, out_dir: pathlib.Path) -> int:
    out_dir.mkdir(parents=True, exist_ok=True)
    count = 0
    for raw_path in sorted(raw_dir.glob("*.raw")):
        data = raw_path.read_bytes()
        if len(data) < 4 + 131 * 64:
            continue
        is_gx, ann, lw, lh = data[0], data[1], data[2], data[3]
        px = data[4:]

        if is_gx:
            bg_lcd = (196, 210, 198)
            fg_lcd = (24, 38, 48)
            bezel = (36, 40, 46)
            border = (78, 86, 98)
            accent = (108, 178, 130)
        else:
            bg_lcd = (198, 206, 176)
            fg_lcd = (28, 34, 24)
            bezel = (44, 42, 40)
            border = (96, 90, 82)
            accent = (218, 132, 62)

        img = Image.new("RGB", (W, H), bezel)
        draw = ImageDraw.Draw(img)
        draw.rectangle([1, 1, W - 2, H - 2], outline=border, width=2)
        draw.rectangle(
            [PAD_X - 4, PAD_TOP - 4, W - PAD_X + 3, H - PAD_BOT + 3],
            fill=(22, 24, 22),
        )
        draw.rectangle(
            [PAD_X - 2, PAD_TOP - 2, W - PAD_X + 1, H - PAD_BOT + 1],
            fill=bg_lcd,
        )

        tag = (
            "XWay48 Headless Capture  |  HP 48GX ROM"
            if is_gx
            else "XWay48 Headless Capture  |  HP 48SX ROM"
        )
        draw.text((PAD_X, 7), tag, fill=accent)

        for y in range(lh):
            row_off = y * lw
            py0 = PAD_TOP + y * SCALE
            for x in range(lw):
                if px[row_off + x]:
                    px0 = PAD_X + x * SCALE
                    draw.rectangle(
                        [px0, py0, px0 + SCALE - 1, py0 + SCALE - 1],
                        fill=fg_lcd,
                    )

        out_png = out_dir / (raw_path.stem + ".png")
        img.save(out_png, optimize=True)
        count += 1
    return count


if __name__ == "__main__":
    raw_arg = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path("/tmp/xway48_raw_lcd")
    out_arg = pathlib.Path(sys.argv[2]) if len(sys.argv) > 2 else pathlib.Path(__file__).resolve().parent.parent
    n = render_all(raw_arg, out_arg)
    print(f"[render_lcd_pngs] Rendered {n} PNG files into {out_arg}")
