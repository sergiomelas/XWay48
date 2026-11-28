# XWay48 V0.0.4 (M4 — Interface & Backend Gluing, Per-ROM State, 8-Language GResource i18n, Illustrated User Guide & 3-OS Finalization) Detailed Technical Changelog

> [!NOTE]
> **🧪 ISA-88 QUALIFICATION STATUS: `v0.0.4` (M4 FINALIZATION — READY FOR 7-PLATFORM LIVE FAT)**  
> `v0.0.4` finalizes the **3-Zone / 4-Contract ISO C11 HAL** frontend/backend integration across **Linux**, **FreeBSD 14.x/15.x / GhostBSD**, and **Windows `7 ⟷ 11+`** (`7` target platforms), passing all **6 HAL Purity Firewall Gates GREEN** (`0` `libX11`/`libXext` on Linux/FreeBSD, **Zero-DLL Gate GREEN** on Windows with evergreen `System32` OS DLLs only).  
> Active 7-Platform FAT Protocol: [`FAT/2026-11-28 FAT 0.0.3.txt`](../FAT/2026-11-28%20FAT%200.0.3.txt) (all `[  ]` pending human live Gate 2 qualification).

Release Series: **V0.0.x Series (M0–M4 Architecture, Bring-Up & Finalization)**  
Current Milestone: **V0.0.4 (`M4` — Interface & Backend Gluing and Finalization)**  
Status: **BUILT ACROSS LINUX (`.deb`/`.rpm`), FREEBSD 15.1 (`.pkg`) & WINDOWS (`xway48.exe` / `Setup.exe`) — PENDING FULL 7-PLATFORM FAT SIGN-OFF**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001` Rev 2.2)
- [`Documentation/Architecture/SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) (`DOC-ARCH-CORE-002` Rev 2.2)
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003` Rev 2.5)
- [`Documentation/Architecture/HAL_AUDIO_AND_IO.md`](../Documentation/Architecture/HAL_AUDIO_AND_IO.md) (`DOC-ARCH-IO-004` Rev 2.2)
- [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) (`DOC-ARCH-LIN-005` Rev 2.1)
- [`Documentation/Architecture/HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) (`DOC-ARCH-BSD-006` Rev 2.1)
- [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md) (`DOC-ARCH-WIN-007` Rev 2.1)

---

## 1. 🔒 3-OS Single-Instance Kernel Lock & Per-ROM Isolated RAM State Slots (`src/`, `hal/`)

- **Why (Problem / Root Cause):**
  1. Launching a second XWay48 process concurrently could race on shared RAM/state files (`hp48`, `ram`, `port1`, `port2`), risking silent state corruption.
  2. Switching between HP 48SX and HP 48GX ROMs shared a single flat state directory, overwriting one model's RAM with the other's.
- **How (Technical Implementation):**
  - Added Zone 2 single-instance contracts `x48_hal_acquire_single_instance()` / `x48_hal_release_single_instance()` (`hal/Interfaces/x48_runtime_hal.h`), native URI/folder opener `x48_hal_open_uri()` (replacing all `Gtk.show_uri_on_window()` calls in Zone 3A so Windows uses evergreen `PathCreateFromUrlW()` + `ShellExecuteW()` with zero `gspawn-win64-helper.exe` errors for *User Guide*, *Open Data Folder*, and *About* links, while Linux & FreeBSD use non-blocking double-`fork` `xdg-open`/`gio open`), and `x48_fe_notify_running_instance()` (`hal/Interfaces/x48_display_hal.h`):
    - **Linux & FreeBSD (`runtime_linux.c`, `runtime_bsd.c`):** Non-blocking POSIX `flock(LOCK_EX | LOCK_NB)` on `<data_dir>/xway48.lock` paired with `GLib.Application.activate()` D-Bus focus raise.
    - **Windows (`runtime_win32.c`):** Named `CreateMutexW()` guard + `FindWindowW()` / `SetForegroundWindow()` activation of the running window.
  - Implemented FNV-1a content-hashed per-ROM persistent state slots `<data_dir>/states/<sx|gx>-<hash>/` in `src/init.c` and `src/core/core_input.c` (`x48_core_rom_has_saved_state()`, `x48_core_load_rom(path, save_current, &model)` with live host wall-clock resync, `x48_core_request_quit_ex(save_state)`).
  - Added atomic in-RAM `x48_core_snapshot_{save,restore}()` (preserving host clock continuity) plus `x48_core_is_idle()` / `x48_core_get_kbd_scans()` deterministic Saturn handshakes in `src/core/core_input.c` and `src/actions.c`.
- **Result (Outcome):**
  - Second launches cleanly focus the active window across Linux, FreeBSD, and Windows with zero RAM races.
  - Hot-switching `HP 48SX ⟷ HP 48GX` preserves independent persistent RAM/stack/variables per ROM image.

---

## 2. 🎛️ Streamlined Global Menu, Compact Preferences Dialog, 8-Language `GResource` i18n & Easter Egg (`src/frontend/gtk3/`, `po/`, `data/`)

- **Why (Problem / Root Cause):**
  1. Scattering toggles across a separate `View` menu cluttered the top bar and lacked explicit persistence controls for ROM switching and exit behavior.
  2. External `/usr/share/locale/` `.mo` files would break the Windows Zero-DLL portable monolith and complicate FreeBSD/Linux self-contained packaging.
- **How (Technical Implementation):**
  - **Streamlined Menu & Compact `PreferencesDialog.vala`:** Consolidated the top menu to **`File | Edit | Help`** and introduced a compact single-card **`File → Preferences…`** dialog covering **State & RAM Persistence** (`On ROM switch`, `On exit`: `save` / `ask` / `discard`), **Display, CPU & Audio** (`Frameless`, `Throttle CPU`, `Mute beeper`), and **Serial / Wire I/O** read-only endpoints. Extended `Settings.vala` with fault-tolerant `StatePolicy` enum validation without clobbering malformed `settings.ini` files.
  - **Monolithic 8-Language `GResource` Localization (`x48_i18n.{h,c}`, `po/generate_translations.py`, `po/README.md`):** Embedded compiled `.mo` catalogs directly in RAM inside `data/xway48.gresource.xml` across **8 languages** (`en`, `ca`, `de`, `es`, `fr`, `it`, `uk`, `zh_CN` — **`100/100` translated strings, 100% coverage**, zero external locale files), automatically discovered and compiled by Meson (Linux), `BuildBsd.sh` (FreeBSD), and `BuildWin.sh` (Windows).
  - **3-Tab `AboutDialog.vala` & `VERSION` Credits:** Dynamically parses `[Credits]` groups (`lead`, `translators`) from embedded `VERSION` and connects `Ctrl+Alt+Shift+Click` on the About emblem to the secret non-destructive looping `EasterEgg.vala` showcase (using 100% real hardware keys, pure RPN, act title banners, instant interrupt on any click/key, and wrapped `VERSION` credits).
- **Result (Outcome):**
  - Clean, uncluttered desktop UI with 100% localized strings across all 7 target platforms and zero external runtime assets required.

---

## 3. 📖 31-Chapter Offline-Illustrated User Guide & Reproducible Headless LCD Capture Suite (`Documentation/`, `UserGuide.vala`, `data/`)

- **Why (Problem / Root Cause):**
  1. New and returning HP 48 users needed a comprehensive, legally clean, original emulator manual covering both XWay48 workflows and every HP 48SX & HP 48GX subsystem with authentic visual examples.
  2. Embedded HTML manual viewing (`Help → User Guide…`) must render all illustrations cleanly **100% offline** (and prior to remote publication) across Linux, FreeBSD, and Windows.
- **How (Technical Implementation):**
  - Authored the complete **31-chapter original `Documentation/USER_GUIDE.md`** (Part 1 XWay48 Multi-OS Emulator, Part 2 Beginner RPN & Common Emulated ROM Guide including expanded Ch. 19 Matrices & Linear Algebra, Part 3 HP 48SX Specifics, Part 4 HP 48GX Specifics, Part 5 SX vs GX Matrix, Flags `-1..-64`, Menu Numbers, and Verified Command Dictionary of ~350+ official commands).
  - Built the reproducible headless capture pipeline under `Documentation/User Guide Generated Pictures/Scraper Code/` (`doc_capturer.c` linked directly against Zone 1 `libx48core` with 6-worker parallel execution, `render_lcd_pngs.py` 4× nearest-neighbor lossless SX olive / GX slate renderer, and POSIX `/bin/sh` `generate_all_figures.sh`), producing **58 authentic lossless LCD PNGs** (`277 KB` total) documented 1:1 in `Documentation/User Guide Generated Pictures/README.md`.
  - Embedded all **58 PNGs** + compact `data/alpha_banner.jpg` inside `data/xway48.gresource.xml` and updated `UserGuide.vala` to extract all embedded media dynamically beside `xway48_user_guide.html` in `<cache_dir>/` for zero-network local rendering.
  - Added Alpha release banners (`Alpha Release Pic - github.png`, `Alpha Release Pic - Social.png`) and the **Live Emulated ROM Gallery & Quick Command Examples** section to root `README.md`.
- **Result (Outcome):**
  - `36/36` internal TOC anchors verified across GitHub Markdown and `UserGuide.vala`; `59/59` embedded figures verified offline across all 3 operating systems.

---

## 4. 🧹 Legacy Upstream `x48` Archive, FAT Test Helpers & 3-OS `v0.0.4` Deliverables

- **Why (Problem / Root Cause):**
  - Legacy 1994–2022 `x48` Autotools/X11 build files (`configure`, `Makefile*`, `src/x48_x11.*`, `src/lcd.c`, `src/main.c`, `DEBIAN/`, `rpm/`) cluttered the active repository root and risked accidental confusion with the modern Meson + 3-OS HAL build system.
- **How (Technical Implementation):**
  - Relocated legacy upstream `x48` files cleanly into `Documentation/Historic/x48_upstream/` while keeping the active tree 100% pure Zone 1/2/3.
  - Added multi-OS FAT environment & localization test helpers and compositor cheatsheets under `FAT/Test Files/` (`Freedesktop/` and `Windows/`).
  - Bumped Single Source of Truth `VERSION` (`0.0.4`), `meson.build`, `hal/Windows/runtime_win32.c`, and `hal/Windows/xway48.manifest`, synced `Documentation/Architecture/*.md`, and rebuilt all 3-OS deliverables sequentially:
    - **Linux (`build/linux/`):** `xway48`, `xway48_0.0.4_amd64.deb`, `xway48-0.0.4-1.x86_64.rpm` — **Gates 1–5 GREEN**, `0` warnings.
    - **Windows (`build/windows/`):** `xway48.exe` (Zero-DLL PE32+), `XWay48-0.0.4-Setup.exe` — **Gates 1–4 & Gate 6 Zero-DLL GREEN**, `0` warnings.
    - **FreeBSD 15.1 (`build/bsd/`):** `xway48`, `xway48-0.0.4.pkg` — **Gates 1–5 GREEN**, `0` warnings, `0` `/proc`/`/sys`.
- **Result (Outcome):**
  - Clean, self-contained `v0.0.4` (`M4`) multi-OS milestone baseline ready for live dogfooding and 7-platform ISA-88 FAT qualification.
