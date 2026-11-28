# XWay48 V0.0.2 (M2 — Full Interactive 49-Button HP 48SX/48GX Vector Faceplate, PangoCairo Unicode, HiDPI & Resize) Detailed Technical Changelog

> [!NOTE]
> **🎨 ISA-88 MILESTONE: `v0.0.2` (M2 — Commit `58db68a`, `2026-11-28`, `3` files changed, `+639 / -81` lines)**  
> Replaced the M1 LCD-only prototype with the complete interactive **49-button HP 48SX & HP 48GX vector faceplate**, full PangoCairo Unicode typography, exact inverse pointer hit-testing across arbitrary window sizes and fractional HiDPI scales, clipboard integration, and Drag-and-Drop ROM loading.

Release Series: **V0.0.x Series (M0–M3 Architecture & Multi-OS Bring-Up)**  
Current Milestone: **V0.0.2 (`M2` — Full Interactive HP 48SX & HP 48GX Faceplate, HiDPI & Resize)**  
Status: **CONCLUDED (`58db68a`)**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003`)

---

## 1. 📐 Declarative 49-Button HP 48SX & HP 48GX Hardware Layout (`src/frontend/gtk3/faceplate_layout.h`, 184 L)

- **Why (Problem / Root Cause):**
  - Classic `x48` hardcoded button bitmaps and X11 coordinates inside a 4,468-line `src/x48_x11.c` file, which cannot scale cleanly to modern HiDPI / fractional displays (`125%`, `150%`, `200%`) or resize smoothly.
  - HP 48SX and HP 48GX differ in color scheme (SX orange/blue with boxed orange shift outlines vs. GX violet/teal), secondary shift legends, and model badge (`48SX SCIENTIFIC` vs. `48GX 128K RAM`).
- **How (Technical Implementation):**
  - Created `src/frontend/gtk3/faceplate_layout.h` encoding all 49 hardware keys (`A`–`F`, `MTH`–`ON`, `ENTER`, `0`–`9`, arithmetic operators, Left/Right Shift, Alpha) in exact logical coordinates on a `334×672` (`1:2`) vector canvas, including primary labels, alpha letters (`A`–`Z`), SX and GX left/right shift legends, `boxed_left` flags, and `ATTN`/`CANCEL` sub-labels.
- **Result (Outcome):**
  - Single declarative source of truth driving both vector rendering and mouse hit-testing for HP 48SX and HP 48GX without a single bitmap button asset.

---

## 2. 🎨 PangoCairo Vector Rendering, Inverse Hit-Testing & HiDPI (`src/frontend/gtk3/frontend_gtk3.c`, `+533/-81` L; `meson.build`)

- **Why (Problem / Root Cause):**
  - Cairo's toy text API (`cairo_show_text`) lacks Unicode font fallback, producing missing-glyph boxes (`□`) for HP 48 mathematical symbols (`▲ ▼ ◀ ▶ ← ↰ ↱ √ − → ∂ ∫ Σ π ∠ ↵`).
  - Resizing the calculator window or moving across HiDPI monitors requires pointer clicks to map back to the exact logical key rectangle with zero drift.
- **How (Technical Implementation):**
  - Added `pangocairo` dependency in `meson.build` and switched all faceplate labels to `pango_cairo_show_layout()` for full cross-platform Unicode fallback.
  - Rendered the complete vector HP badge, recessed LCD bezel, olive-green LCD glass, 6 annunciators, `CAIRO_FILTER_NEAREST` `131×64` matrix, and all 49 beveled keys with visual press depression (`+1.5 px`) on a flush dark chassis (zero side matte).
  - Cached `(view_scale, view_off_x, view_off_y)` during `on_draw()` and computed exact inverse coordinates `lx = (x - view_off_x) / view_scale - 24.0`, `ly = (y - view_off_y) / view_scale - 224.0` in `hit_test_button()`.
  - Added `GtkClipboard` Level 1 stack copy / numeric paste and `text/uri-list` Drag-and-Drop ROM loading.
- **Result (Outcome):**
  - Pixel-accurate mouse clicking and razor-sharp vector typography at `100%`, `125%`, `150%`, and `200%` display scales across arbitrary window sizes, with zero missing-glyph boxes and zero `libX11` linkage.
