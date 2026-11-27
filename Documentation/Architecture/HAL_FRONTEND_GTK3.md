# 🎨 XWAY48 FRONTEND & WAYLAND COMPOSITOR HAL SPECIFICATION (`HAL_FRONTEND_GTK3`)

> **Canonical Specification for Zone 2 (`hal/Interfaces/x48_frontend.h`) & Zone 3 Native Wayland GTK3 + Cairo Frontend**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-FE-003` • **Revision `1.0`** (`2026-11-28` • `MOC-0.1.0-ARCH-001` Design-Before-Build)  
> **Target Compositors:** KDE Plasma 6 (`KWin`) • GNOME Shell (`Mutter`) • Labwc (`wlroots`)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [SATURN_CORE_ENGINE.md](SATURN_CORE_ENGINE.md) • [HAL_AUDIO_AND_IO.md](HAL_AUDIO_AND_IO.md)

---

## 1. Zone 2 Frozen Translator Contract (`hal/Interfaces/x48_frontend.h`)

All communication between the Saturn Core (`Zone 1`) and any UI/Display/Input frontend (`Zone 3`) crosses **exclusively** through `hal/Interfaces/x48_frontend.h`:

```c
#ifndef X48_FRONTEND_H
#define X48_FRONTEND_H

#include <stdbool.h>
#include <stdint.h>

#define X48_LCD_WIDTH   131
#define X48_LCD_HEIGHT   64

/* Canonical annunciator bitmask (normalized from Saturn hardware bits) */
#define X48_ANN_LEFT    (1u << 0)
#define X48_ANN_RIGHT   (1u << 1)
#define X48_ANN_ALPHA   (1u << 2)
#define X48_ANN_BATTERY (1u << 3)
#define X48_ANN_BUSY    (1u << 4)
#define X48_ANN_IO      (1u << 5)

typedef enum {
    X48_MODEL_SX = 0,
    X48_MODEL_GX = 1
} x48_model_t;

typedef struct {
    uint8_t pixels[X48_LCD_HEIGHT][X48_LCD_WIDTH]; /* 0 = off, 1 = on */
    uint8_t annunciators;                          /* X48_ANN_* mask */
    uint8_t contrast;                              /* 0..31 */
    bool    display_on;
    bool    dirty;
} x48_lcd_state_t;

/* Core -> Frontend */
int  x48_fe_init(int argc, char **argv, x48_model_t model);
void x48_fe_shutdown(void);
void x48_fe_present_lcd(const x48_lcd_state_t *lcd);
void x48_fe_set_connections(const char *wire, const char *ir);
void x48_fe_audio_set_level(int level);
bool x48_fe_poll_events(void);
void x48_fe_wait_event(int timeout_ms);
bool x48_fe_quit_requested(void);

/* Frontend -> Core */
void x48_core_key_event(int button_id, bool pressed);
void x48_core_release_all_keys(void);
void x48_core_request_quit(void);

#endif /* X48_FRONTEND_H */
```

---

## 2. Zone 3 GTK3 + Cairo Native Wayland Architecture (`src/frontend/gtk3/`)

### 2.1 Native Wayland Window & Decorations
- **Native Backend:** Uses standard `GtkApplication` / `GtkApplicationWindow` on `GDK_BACKEND=wayland` (never forcing X11/XWayland).
- **Window Decorations (CSD/SSD Parity):**
  - Uses standard GTK3 `GtkHeaderBar` (clean title `"XWay48 — HP 48GX"` / `"XWay48 — HP 48SX"`, compact menu button for *Load ROM…*, *Load Object…*, *Reset*, *Save State*, *Preferences*, *About*) so the window renders identically with crisp client-side decorations across **GNOME Shell (`Mutter`)**, **KDE Plasma 6 (`KWin`)**, and **Labwc (`wlroots`)**.
  - Sets `gtk_window_set_wmclass` / `g_set_prgname("xway48")` matching `xway48.desktop` so Wayland compositors display the proper application icon and taskbar grouping.
- **Zero-Freeze Lifecycle:** Window close (`delete-event`) signals `x48_core_request_quit()`, allowing the Core to execute `exit_emulator()` (saving `hp48`/`ram`/`port1`/`port2` atomically) before GTK teardown.

### 2.2 Rendering Pipeline (M1 LCD ➔ M2 Full SX/GX Faceplate)
All drawing occurs inside a single `GtkDrawingArea` `draw` callback using **Cairo**:

1. **M1 (`v0.2.0` — Live LCD Canvas):**
   - Renders the classic HP 48 olive/sage LCD bezel, the 6 annunciator icons (decoded from `src/bitmaps/ann_*.h` 1-bit XBM into Cairo A8 alpha masks), and the `131×64` LCD pixel grid using `CAIRO_FILTER_NEAREST` for razor-sharp, non-blurry LCD pixels.
   - Contrast (`0..31`) smoothly interpolates active pixel color between LCD background and dark LCD ink.
2. **M2 (`v0.3.0` — Full HP 48 SX & GX Faceplate):**
   - Ports the complete 49-button geometry, 3D beveled keycaps, pressed-state depression animation, menu keys (`A`–`F`), orange left-shift & blue/green right-shift labels, alpha letters, and SX/GX model color palettes from legacy `src/x48_x11.c` into a scalable Cairo vector + XBM-glyph renderer.
   - **Aspect-Ratio-Preserving Resize & HiDPI:** Uses a canonical logical coordinate space (e.g., `340×730` for portrait, plus optional compact/landscape mode) mapped uniformly via `cairo_scale(cr, s, s)` while respecting `gtk_widget_get_scale_factor()`.
   - **Hit-Testing:** Pointer coordinates `(x, y)` are inverted through the exact same logical transform to resolve button index `0..48` accurately at any window size or fractional HiDPI scale (`1.0x`, `1.25x`, `1.5x`, `2.0x`).

### 2.3 Keyboard Mapping (`GdkEventKey` / `xkbcommon` via GDK)
- Uses GDK keyvals (`GDK_KEY_*`) delivered natively from Wayland `wl_keyboard` / `xkbcommon`.
- Preserves classic `x48` keyboard shortcuts (`0`–`9`, `.`, `+`, `-`, `*`, `/`, `Return` → `ENTER`, `BackSpace` → `<-`, `Delete` → `DEL`, `Escape` → `ON/CANCEL`, arrows, `a`–`z` / `A`–`Z`, `F1`–`F6` → menu keys `A`–`F`, left/right shift mappings).
- Calls `x48_core_release_all_keys()` on `focus-out-event` to prevent stuck keys when switching windows.

### 2.4 Clipboard & Drag-and-Drop (M3 / `v0.4.0`)
- **Clipboard (`GtkClipboard`):** Copy Level 1 RPL stack string to Wayland clipboard; paste plain text / numbers onto the HP 48 stack or command line.
- **Drag-and-Drop (`gtk_drag_dest_set`):** Dropping an HP 48 ROM or binary object file onto the window triggers validated loading via `GtkFileChooserNative` / XDG Desktop Portal.

---

## 3. 3-Compositor Contract Matrix & Safety Invariants

| Behavior | KDE Plasma 6 (`KWin`) | GNOME Shell (`Mutter`) | Labwc (`wlroots`) |
| :--- | :--- | :--- | :--- |
| **Native Wayland Protocol** | `xdg-shell` via GTK3 Wayland backend | `xdg-shell` via GTK3 Wayland backend | `xdg-shell` via GTK3 Wayland backend |
| **Window Decorations** | GTK3 `GtkHeaderBar` CSD (consistent) | GTK3 `GtkHeaderBar` CSD (native GNOME) | GTK3 `GtkHeaderBar` CSD (consistent) |
| **HiDPI / Fractional Scaling** | Cairo logical scaling + crisp `CAIRO_FILTER_NEAREST` LCD | Cairo logical scaling + crisp `CAIRO_FILTER_NEAREST` LCD | Cairo logical scaling + crisp `CAIRO_FILTER_NEAREST` LCD |
| **Dialogs (`Load ROM/Object`)** | `GtkFileChooserNative` (Portal / native) | `GtkFileChooserNative` (Portal / native) | `GtkFileChooserNative` (Portal / GTK fallback) |
| **Focus-Out Key Safety** | `focus-out-event` releases pressed keys | `focus-out-event` releases pressed keys | `focus-out-event` releases pressed keys |
| **Independent Dialogs** | Never force artificial `transient_for` lockups; clean modal/non-modal lifecycle | Prevents Mutter `meta_window_unmanage` issues (WayPlank Pitfall #2) | Clean stacking & focus return |
