# 🎨 XWAY48 SHARED PORTABLE GUI FRONTEND SPECIFICATION (`HAL_FRONTEND_GTK3`)

> **Canonical Specification for Zone 2 (`hal/Interfaces/x48_display_hal.h`) & Zone 3A Shared Portable Modular Vala + GTK3 + Cairo + PangoCairo Frontend (`src/frontend/gtk3/`)**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-FE-003` • **Revision `2.6`** (`2026-11-29` • `MOC-0.0.4-TIME-001` — Deterministic End-of-Period Flag `x48_core_get_period_seq()`, PI-DPLL Lock Handshake `x48_core_is_pll_locked()` with 500 ms Stabilization Timeout in `EasterEgg.vala`)  
> **Target Platforms (7):** Linux (`KWin`, `Mutter`, `Labwc`) • FreeBSD (`KWin`, `Mutter`, `Labwc`) • Windows (`7 ⟷ 11+` Win32/DWM)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [SATURN_CORE_ENGINE.md](SATURN_CORE_ENGINE.md) • [HAL_AUDIO_AND_IO.md](HAL_AUDIO_AND_IO.md)

---

## 📌 Table of Contents

1. [Zone 2 Display & Input Translator Contract (`hal/Interfaces/x48_display_hal.h`)](#1-zone-2-display--input-translator-contract-halinterfacesx48_display_halh)
2. [Zone 3A Modular Vala Rendering & Event Pipeline (Mermaid Architecture)](#2-zone-3a-modular-vala-rendering--event-pipeline-mermaid-architecture)
3. [49-Button HP 48SX & HP 48GX Vector Faceplate & Inverse Hit-Testing](#3-49-button-hp-48sx--hp-48gx-vector-faceplate--inverse-hit-testing)
4. [Aspect-Ratio Geometry Lock & Zero-Jitter Resize Contract](#4-aspect-ratio-geometry-lock--zero-jitter-resize-contract)
5. [ROM Library Manager, First-Run Wizard & Global Menu](#5-rom-library-manager-first-run-wizard--global-menu)
6. [Smart Hybrid Keyboard Mapping & Focus-Out Safety](#6-smart-hybrid-keyboard-mapping--focus-out-safety)
7. [7-Platform Windowing & Compositor Contract Matrix](#7-7-platform-windowing--compositor-contract-matrix)

---

## 1. Zone 2 Display & Input Translator Contract (`hal/Interfaces/x48_display_hal.h`)

Zone 3A (`src/frontend/gtk3/`) communicates with Zone 1 (`src/core/`) **exclusively** through pure C11 types and functions in `hal/Interfaces/x48_display_hal.h` (included by umbrella `x48_frontend.h`) and bound to Vala via `src/frontend/gtk3/vapi/x48_hal.vapi` + thin ISO C11 ABI bridge `src/frontend/gtk3/x48_faceplate_data.{h,c}`:

| Symbol | Direction | Semantic Contract |
| :--- | :---: | :--- |
| `x48_fe_init(argc, argv, model)` | Core → UI | Initializes `Gtk.Application`, `Gtk.ApplicationWindow`, `GLib.Menu` Global Menu, `FaceplateView`, `Settings`, `RomManager`, and calls `x48_hal_audio_init()`. |
| `x48_fe_shutdown()` | Core → UI | Persists `settings.ini`, calls `x48_hal_audio_shutdown()`, frees Cairo surfaces, destroys window cleanly. |
| `x48_fe_present_lcd(const x48_lcd_state_t *lcd)` | Core → UI | Copies `131×64` pixels into RGB24 `lcd_surface` with contrast `0..31` shading and queues `queue_draw()`. |
| `x48_fe_poll_events()` / `x48_fe_wait_event(ms)` | Core → UI | Cooperative GLib/GTK main-context dispatch (`MainContext.default().iteration()`); zero `SIGALRM`, ~0% idle CPU in `SHUTDN`. |
| `x48_fe_set_connections(wire, ir)` | Core → UI | Stores active wire/IR endpoint names for status display. |
| `x48_fe_prompt_rom_file(out, size)` | Core → UI | Opens the First-Run ROM Setup Wizard (*Download from hpcalc.org…* or *Import Local File…*) when no ROM exists in `<data_dir>/roms/` or legacy `~/.hp48/`. |
| `x48_fe_notify_running_instance()` | Core → UI | Notifies an already-running XWay48 instance via `GLib.Application.activate()` to deiconify and present its window before secondary instance exits cleanly. |
| `x48_core_key_event(btn, pressed)` | UI → Core | Updates `saturn.keybuf.rows[0..8]` and fires `do_kbd_int()` when appropriate. |
| `x48_core_release_all_keys()` | UI → Core | Clears entire key matrix on `focus-out-event` (zero stuck keys after Alt+Tab). |
| `x48_core_save_state()` / `x48_core_warm_reset()` / `x48_core_cold_reset()` | UI → Core | Invoked by `File` menu actions (*Save State*, *Warm Reset*, *Cold Reset*). |
| `x48_core_rom_has_saved_state(path)` / `x48_core_load_rom(path, save_cur, &model)` | UI → Core | Queries per-ROM slot existence and hot-switches HP 48SX/GX ROMs while saving/restoring per-ROM RAM & resyncing host clock. |
| `x48_core_request_quit_ex(save_state)` | UI → Core | Requests clean shutdown honoring the user's `On exit` persistence policy (`save`, `ask`, `discard`). |
| `x48_core_get_throttle()` / `x48_core_set_throttle(en)` | UI → Core | Toggles the 500 Hz (`T = 2 ms`) Sleep-Controlled PI-DPLL (`True Speed (1x)` vs. `Unthrottled`), resetting PI-DPLL state cleanly on change. |
| `x48_core_snapshot_save()` / `restore()` / `is_idle()` / `get_kbd_scans()` / `get_annunciators()` / `get_period_seq()` / `is_pll_locked()` | UI → Core | Atomic in-RAM state snapshot/restore (with PC clock resync), live normalized `saturn.annunc` query, deterministic end-of-period sync counter, and PI-DPLL lock status (500 ms stabilization timeout) for `EasterEgg.vala`. |
| `x48_core_get_stack_top()` / `x48_core_get_version()` | UI → Core | Reads Level 1 RPL stack string for clipboard copy and `VERSION` for `AboutDialog`. |

---

## 2. Zone 3A Modular Vala Rendering & Event Pipeline (Mermaid Architecture)

Zone 3A is decomposed into focused, OS-agnostic Vala modules plus thin ISO C11 bridges (`x48_faceplate_data.{h,c}`, `x48_i18n.{h,c}`) and a standard GLib `GResource` bundle (`data/xway48.gresource.xml` embedding `USER_GUIDE.md`, `58` lossless headless LCD PNG figures, `data/alpha_banner.jpg`, `VERSION`, and compiled `po/*.mo` catalogs in RAM):

| File (`src/frontend/gtk3/`) | Responsibility |
| :--- | :--- |
| **`XWay48Frontend.vala`** | `Gtk.Application` (unique ID `io.github.sergiomelas.xway48` with `activate` → `present()`), `Gtk.ApplicationWindow`, `GLib.Menu` Global Menu (**`File \| Edit \| Help`**), official Wayland CSD/SSD frameless toggle, geometry hints, Smart Hybrid keymap, clipboard & DnD. |
| **`FaceplateView.vala`** | `Gtk.DrawingArea` (`334×672` logical 1:2 canvas), HP 48SX/GX dark graphite chassis, 49 beveled matte-charcoal keys, PangoCairo Unicode typography, `CAIRO_FILTER_NEAREST` LCD, inverse hit-testing, bezel drag-to-move, right-click LCD frameless toggle, and top-level demo interrupt interception. |
| **`PreferencesDialog.vala`** | Compact single-card `File → Preferences…` dialog consolidating **State & RAM Persistence** (`On ROM switch`, `On exit` policies), **Display, CPU & Audio** toggles (`Frameless`, `Throttle CPU`, `Mute beeper`), and **Serial / Wire I/O** read-only endpoints. |
| **`RomManager.vala`** | `<data_dir>/roms/` library scanner, First-Run Setup Wizard (*Download from hpcalc.org…* `gxrom-r.zip` & `sxrom-j.zip` + *Import Local File…* `.rom`/raw/`.zip`), and dynamic `File → Switch ROM ▸` submenu. |
| **`Settings.vala`** | Non-destructive fault-tolerant key-file persistence (`~/.config/xway48/settings.ini` on Unix, `%LOCALAPPDATA%\xway48\settings.ini` on Windows) validating existence, types, enum values (`save`/`ask`/`discard`), and numeric ranges. |
| **`AboutDialog.vala`** | 3-Tab About Dialog (`About` \| `Credits` dynamically parsed from embedded `VERSION` `[Credits]` groups + Historic x48 \| `License` GPLv3+) and `Ctrl+Alt+Shift+Click` Easter Egg emblem trigger. |
| **`UserGuide.vala`** | Renders embedded `USER_GUIDE.md` from `GResource` into adaptive dark/light HTML, dynamically extracts all `58` embedded lossless LCD PNGs + `alpha_banner.jpg` into `<cache_dir>/` for 100% offline rendering, and supports system-locale auto-translation via `Help → User Guide…`. |
| **`EasterEgg.vala`** | Zero-timer non-destructive looping HP 48SX/48GX showcase driving act-by-act native RPL `DemoLine[]` snippets through `XWay48Frontend.vala`'s `KEYSTATE`/`KEYBUFFER` paste engine (`7 FREEZE`, Turbo plot rendering + 2.0 s Real-Time `PVIEW` holds, dynamic `VERSION` credits, instant RAM snapshot restore on any mouse click or keypress). |
| **`x48_i18n.{h,c}`** | Zero-hardcode monolithic in-memory `.mo` binary search resolver reading `/io/github/sergiomelas/xway48/locale/<lang>/xway48.mo` from `GResource` (9 languages: `en`, `ca`, `de`, `es`, `fr`, `it`, `ru`, `uk`, `zh_CN`; zero external `/usr/share/locale` files). |
| **`vapi/x48_hal.vapi`** | Pure Vala bindings to Zone 2 `x48_frontend.h`, `x48_faceplate_data.h`, and `x48_i18n.h`. |
| **`x48_faceplate_data.{h,c}`** | Thin ISO C11 helper exposing `faceplate_layout.h`, XBM annunciators, RGB24 LCD blit, in-memory Cairo app icon (`x48_native_render_app_icon()`), official `gdk_wayland_window_announce_csd/ssd()` (`#ifdef GDK_WINDOWING_WAYLAND`), and C11 `bool`/`const` ABI shims. |
| **`faceplate_layout.h`** | Declarative 49-button HP 48SX & HP 48GX logical coordinates, shift legends, and SX `boxed_left` flags. |

```mermaid
flowchart TD
    subgraph UI_WIN ["🎨 Zone 3A: src/frontend/gtk3/ (Modular Vala + Thin C11 Helper — 100% OS-Agnostic)"]
        direction TB
        APP["XWay48Frontend.vala (Gtk.Application + Gtk.ApplicationWindow + GLib.Menu Global Menu)"]
        ROM["RomManager.vala ({data_dir}/roms/ • hpcalc.org Downloader • Local Importer • Switch ROM)"]
        SET["Settings.vala (settings.ini Persistence) + AboutDialog.vala (3-Tab Credits & GPLv3+)"]
        FV["FaceplateView.vala (Gtk.DrawingArea — Logical 334x672 1:2 Canvas)"]

        subgraph RENDER ["Cairo + PangoCairo Render Stack"]
            BG["Flush Dark Graphite Chassis (Zero Side Matte)"]
            HDR["Vector HP Logo + HEWLETT PACKARD + 48SX (Gold/Blue) or 48GX (Silver/Teal 128K)"]
            LCD_P["Recessed Bezel + Olive LCD Glass + 6 A8 XBM Annunciators + 131x64 RGB24 (CAIRO_FILTER_NEAREST)"]
            KEYS["49 Beveled Keys from faceplate_layout.h (PangoCairo Full Unicode Fallback + Press Depression)"]
        end

        subgraph INPUT ["Unified Input & Desktop Integration"]
            PTR["Mouse Press/Release -> Inverse Transform -> hit_test_button(0..48) + Bezel Drag + LCD Right-Click"]
            KBD["Gdk.EventKey -> Smart Hybrid Keymap (PC Shift Pure; F1-F6=A-F; [/CtrlL=LShift; ]/CtrlR=RShift; Alt=Alpha)"]
            CLIP["Gtk.Clipboard (Copy Level 1 / Paste Numbers / Paste String & Command — Zero-Timer KEYSTATE/KEYBUFFER) + DnD"]
            GEOM["Gdk.WindowHints (MIN_SIZE | ASPECT 334:672 — Zero-Jitter Native Maximize/Restore, Zero MAX_SIZE)"]
        end

        APP --- FV
        APP --- ROM
        APP --- SET
        FV --> RENDER
        FV --> INPUT
    end

    PTR ==>|"x48_core_key_event()"| Z2["Zone 2: hal/Interfaces/"]
    KBD ==>|"x48_core_key_event()"| Z2
    APP ==>|"Save / Reset / Throttle / Load ROM"| Z2
```

---

## 3. 49-Button HP 48SX & HP 48GX Vector Faceplate & Inverse Hit-Testing

- **Declarative Layout (`src/frontend/gtk3/faceplate_layout.h`):** Stores exact upstream logical coordinates (`x ∈ [0..286]`, `y ∈ [0..426]`), sizes (`36×23` menu keys, `36×26` scientific keys, `86×26` `ENTER`, `46×26` digit/operator keys), primary labels, alpha letters (`A`–`Z`), SX orange/blue (with `boxed_left` orange outlines) vs GX violet/teal shift labels, and `ATTN`/`CANCEL` sub-labels.
- **PangoCairo Typography & 3D Sculpted Keycaps:** All text renders via `Pango.cairo_show_layout()` (never Cairo's toy `show_text()`), with bold legible sizing (`15.5 pt` digits, `7.8 pt` single / `6.0 pt` dual shift legends, `8.0 pt` Alpha) guaranteeing 100% Unicode font fallback (`▲ ▼ ◀ ▶ ← ↰ ↱ √ − → ∂ ∫ Σ π ∠ ↵`) across Linux, FreeBSD, and Windows. All 49 keys feature subtle 3D sculpted depth (base skirt, soft drop shadow, vertical top-face bevel gradient, and press depression).
- **Exact Inverse Hit-Testing:**
  - During `draw()`, `view_scale = min(alloc_w / 334.0, alloc_h / 672.0)`, `view_off_x`, `view_off_y` are cached.
  - On `button-press-event(x, y)`: `lx = (x - view_off_x) / view_scale - 24.0`, `ly = (y - view_off_y) / view_scale - 224.0` maps pointer coordinates to the exact button `0..48` at **any** window size or fractional HiDPI scale (`100%`, `125%`, `150%`, `200%`).

---

## 4. Aspect-Ratio Geometry Lock & Zero-Jitter Resize Contract

XWay48 enforces the `334:672` (`1:2`) faceplate aspect ratio strictly through native `Gdk.Geometry` hints (`Gdk.WindowHints.MIN_SIZE | Gdk.WindowHints.ASPECT`, **never** combining `MAX_SIZE` with `ASPECT` because Win32 `WM_GETMINMAXINFO` collapses Maximize to `240×483`, and **zero** competing asynchronous `window.resize()` calls during compositor grabs):

- **Clean Diagonal 1:2 Resize:** The compositor constrains drag edges smoothly with zero jitter and zero black borders.
- **Native Maximize & Restore:** Maximizing expands cleanly to full workarea height across KWin, Mutter, Labwc, and Win32; unmaximizing restores the window to the user's exact pre-maximize position and size.

---

## 5. ROM Library Manager, First-Run Wizard & Global Menu

- **Global Menu (`Gtk.Application` + `GLib.Menu`):** Exposes standard top-level menus (**`File | Edit | Help`**) that integrate natively with KDE Plasma 6 Global Menu, GNOME, Labwc, and Windows in-window menubars (`show_menubar = !frameless`). Display, CPU throttle, audio mute, RAM persistence policies, and Serial PTY info live inside **`File → Preferences…`**.
- **ROM Library (`<data_dir>/roms/`):**
  - On first launch (when no ROM exists in `<data_dir>/roms/` and no legacy `~/.hp48/` migration applies), `RomManager` presents a 2-option Setup Wizard:
    1. **Download from hpcalc.org…** — downloads and auto-installs official `gxrom-r.zip` (HP 48GX Rev R) and/or `sxrom-j.zip` (HP 48SX Rev J) into `<data_dir>/roms/`.
    2. **Import Local File…** — native `Gtk.FileChooserNative` accepting `.rom`, raw ROM images, or `.zip` archives.
  - When ROMs are installed, `File → Switch ROM ▸` dynamically lists every installed ROM for one-click model switching, alongside *Download ROM from hpcalc.org…* and *Import Local ROM…*.

---

## 6. Smart Hybrid Keyboard Mapping & Focus-Out Safety

- **PC `Shift` stays a pure PC modifier** (never mapped to HP 48 `◀`/`▶`) so shifted characters (`+`, `*`, `(`, `)`, `'`) work seamlessly on US, Italian, German, and all international layouts.
- **Dedicated HP 48 Modifiers:** `[` / `Left Ctrl` = Left-Shift (`◀`), `]` / `Right Ctrl` = Right-Shift (`▶`), `Alt` = Alpha (`α`).
- **Menu & Navigation:** `F1`–`F6` = `A`–`F`, `Tab` = `NXT`, `Escape` = `ON/CANCEL`, `Enter` = `ENTER`, `BackSpace` = `←`, `Delete` = `DEL`, Arrow keys = `↑ ↓ ← →`, `Ctrl+Shift+Q` = Save & Quit.
- **Stuck-Key Protection:** `focus-out-event` clears `pressed_buttons[49]`, resets `mouse_active_btn = -1`, and calls `x48_core_release_all_keys()`.

---

## 7. 7-Platform Windowing & Compositor Contract Matrix

| Capability | Linux & FreeBSD `KWin` | Linux & FreeBSD `Mutter` | Linux & FreeBSD `Labwc` | Windows `7 ⟷ 11+` (`Win32`) |
| :--- | :--- | :--- | :--- | :--- |
| **Display Backend** | Native Wayland (`xdg-shell`) | Native Wayland (`xdg-shell`) | Native Wayland (`xdg-shell`) | Native Win32 GDK (Zero-DLL static) |
| **Framed Window** | Native SSD (`zxdg_decoration_manager_v1`) + Global Menu / `Gtk.ApplicationWindow` menubar | GTK3 frame + `Gtk.ApplicationWindow` menubar | Native SSD (`zxdg_decoration_manager_v1`) + menubar | Native Win32 titlebar + `Gtk.ApplicationWindow` menubar |
| **Frameless Mode** *(View → Frameless & Right-Click on LCD)* | `set_decorated(false)` + `gdk_window_set_decorations(0)` + official `gdk_wayland_window_announce_csd()` (toggles KWin SSD off live, even with `libgtk-nocsd.so.0` preloaded; restores via `announce_ssd()`) | `set_decorated(false)` + `gdk_window_set_decorations(0)` + `gdk_wayland_window_announce_csd()` | `set_decorated(false)` + `gdk_window_set_decorations(0)` + `gdk_wayland_window_announce_csd()` | `set_decorated(false)` + `gdk_window_set_decorations(0)` (strips `WS_CAPTION \| WS_THICKFRAME`) |
| **Bezel Drag-to-Move** | `begin_move_drag()` on non-button bezel (`xdg_toplevel.move`) | `begin_move_drag()` on non-button bezel | `begin_move_drag()` on non-button bezel | `begin_move_drag()` (`WM_NCLBUTTONDOWN`) |
| **Aspect Ratio** | `MIN_SIZE \| ASPECT` (`334:672`, zero `MAX_SIZE`) | `MIN_SIZE \| ASPECT` (`334:672`, zero `MAX_SIZE`) | `MIN_SIZE \| ASPECT` (`334:672`, zero `MAX_SIZE`) | `MIN_SIZE \| ASPECT` (`334:672`, zero `MAX_SIZE`) |
| **HiDPI / Fractional** | Cairo + PangoCairo + `NEAREST` LCD | Cairo + PangoCairo + `NEAREST` LCD | Cairo + PangoCairo + `NEAREST` LCD | Per-Monitor DPI + Cairo + `NEAREST` |
| **File Dialog (`ROM`)** | `Gtk.FileChooserNative` (Portal) | `Gtk.FileChooserNative` (Portal) | `Gtk.FileChooserNative` (Portal/GTK) | Native Win32 `IFileOpenDialog` |
| **Clipboard & DnD** | Wayland `wl_data_device` | Wayland `wl_data_device` | Wayland `wl_data_device` | Win32 Clipboard & OLE DnD |

> **Official Wayland Decoration Rule (`MOC-0.0.1-HAL-001` Rev 2.2):** Never call `gtk_window_set_titlebar()` or fake zero-height titlebar hacks on `main_window`. Use `Gtk.ApplicationWindow` + `GLib.Menu` and toggle decorations cleanly via `set_decorated()` + `gdk_window_set_decorations()` + official `#ifdef GDK_WINDOWING_WAYLAND` `gdk_wayland_window_announce_csd()` / `gdk_wayland_window_announce_ssd()`.
