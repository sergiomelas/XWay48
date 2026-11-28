# XWay48 V0.0.3 (M3 — 4-Contract C11 HAL, Modular Vala GTK3 UI, ROM Manager, 200 Hz PI-DPLL, 3-OS / 7-Platform Packaging & Windows AV Hardening) Detailed Technical Changelog

> [!NOTE]
> **🧪 ISA-88 QUALIFICATION STATUS: `v0.0.3` (M3 BRING-UP — READY FOR 7-PLATFORM LIVE FAT)**  
> `v0.0.3` completes the **Deep 3-Zone Dichotomic HAL (`MOC-0.0.1-HAL-001`)** across **Linux**, **FreeBSD 14.x/15.x / GhostBSD**, and **Windows `7 ⟷ 11+`** (`7` target platforms), passing all **6 HAL Purity Firewall Gates GREEN** (`0` `libX11`/`libXext` on Linux/FreeBSD, **Zero-DLL Gate GREEN** on Windows with evergreen `System32` OS DLLs only).  
> Active 7-Platform FAT Protocol: [`FAT/2026-11-28 FAT 0.0.3.txt`](../FAT/2026-11-28%20FAT%200.0.3.txt) (`140` tests defined — `20 × 7` platforms — all `[  ]` pending human live Gate 2 qualification).

Release Series: **V0.0.x Series (M0–M3 Architecture & Multi-OS Bring-Up)**  
Current Milestone: **V0.0.3 (`M3` — Deep 3-Zone Multi-OS HAL, Modular Vala UI, Global Menu, ROM Manager, 200 Hz PI-DPLL & 3-OS Deliverables)**  
Status: **BUILT & SMOKE-VERIFIED ON LINUX, FREEBSD 15.1 & WINDOWS 11 — PENDING FULL 7-PLATFORM FAT SIGN-OFF**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001` Rev 2.1)
- [`Documentation/Architecture/SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) (`DOC-ARCH-CORE-002` Rev 2.1)
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003` Rev 2.3)
- [`Documentation/Architecture/HAL_AUDIO_AND_IO.md`](../Documentation/Architecture/HAL_AUDIO_AND_IO.md) (`DOC-ARCH-IO-004` Rev 2.1)
- [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) (`DOC-ARCH-LIN-005` Rev 2.1)
- [`Documentation/Architecture/HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) (`DOC-ARCH-BSD-006` Rev 2.1)
- [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md) (`DOC-ARCH-WIN-007` Rev 2.1)

---

## 1. 🔀 Zone 2 Frozen 4-Contract Pure ISO C11 Boundary Translators (`hal/Interfaces/`)

- **Why (Problem / Root Cause):**
  - In M1–M2, Zone 1 core files still called POSIX `clock_gettime()`, `gettimeofday()`, `mkdir()`, `sigaction()`, `getenv("HOME")`, and `/dev/ptmx` directly, preventing clean FreeBSD and Windows builds without `#ifdef` spaghetti.
- **How (Technical Implementation):**
  - Partitioned `hal/Interfaces/` into **4 frozen pure ISO C11 headers** (`<stdint.h>`, `<stdbool.h>`, `<stddef.h>` only) plus umbrella `x48_frontend.h`:
    - `x48_display_hal.h`: `x48_lcd_state_t`, `poll`/`wait`, ROM wizard/load, 49-key matrix, Save, Warm/Cold Reset, Throttle get/set, Level 1 stack top, `VERSION`.
    - `x48_audio_hal.h`: `x48_hal_audio_{init,shutdown,set_level,set_muted,is_muted}`.
    - `x48_serial_hal.h`: `x48_hal_serial_{init,baud,transmit,receive}`.
    - `x48_runtime_hal.h`: `x48_hal_monotonic_ns`, `x48_hal_sleep_ns`, `x48_hal_wall_time`, `x48_hal_mkdir_p`, `x48_hal_get_legacy_hp48_dir`, `x48_hal_is_absolute_path`, `x48_hal_join_user_rel_path`, `x48_hal_install_quit_signals`, `x48_hal_download_file`, `x48_hal_extract_zip`.
- **Result (Outcome):**
  - **Gate 3 GREEN** across all 3 OSes; Zone 1 (`libx48core.a`) and Zone 3A (`src/frontend/gtk3/`) have zero OS-driver includes or `#ifdef _WIN32`/`__FreeBSD__` conditionals.

---

## 2. ⚙️ Zone 1 Saturn Core Purification, 200 Hz PI-DPLL, Exact 0.0 s Clock & Win32 Binary I/O (`src/`, `src/core/`)

- **Why (Problem / Root Cause):**
  1. **Cross-OS Compilation Blockers:** `src/debugger.c` used POSIX `fcntl`/`read` (failed on MinGW-w64); `src/actions.c`/`src/register.c` had `#ifdef __FuntionProto__` typos and `src/rpl.c` had format warnings on FreeBSD Clang.
  2. **Clock Drift & CPU Pacing (`CORE-001`):** Upstream `x48`'s 1994 2 µs `gettimeofday()` spin loop drifted ~5 s/min and burned CPU; `T1_TIMER` bit-shift (`<< 9`) and `Timer 2` one-way `(unsigned long)` ratchet caused cumulative drift.
  3. **Critical Windows CRT Data Corruption (`WIN-001`):** `src/romio.c`, `src/init.c`, `src/dump2rom.c`, and `src/mkcard.c` opened binary ROM/RAM/state files with text-mode `"r"`/`"w"` (truncating files at byte `0x1A` and corrupting `0x0A` → `\r\n` on Windows), and `src/init.c` leaked an open `FILE *fp` on `ram` (causing `ERROR_SHARING_VIOLATION` on Windows saves).
- **How (Technical Implementation):**
  - Purified `src/debugger.c` (`fgets`), `src/actions.c`, `src/register.c`, `src/rpl.c`, `src/emulate.c`, `src/timer.c`, `src/init.c`, `src/main_xway48.c`, `src/serial.c`, and added `src/core/config_paths.c` (100% read-only legacy `~/.hp48/` migration).
  - Implemented **200 Hz Sleep-Controlled PI Digital Phase-Locked Loop (`T = 5 ms`)** in `src/emulate.c` (`x48_pll_reset()` on `SHUTDN` wake and hot ROM switch; default `throttle = 1` in `src/core/cli_options.c`).
  - Rebuilt `src/timer.c` around exact 8192 Hz `wall_8192hz_ticks()`, free-running 16 Hz `T1_TIMER` (`>> 9`), true 16-tick underflow (`saturn.timer1 < 0`), and direct wall-clock `Timer 2` lock.
  - Switched every binary `fopen()` in `src/romio.c`, `src/init.c`, `src/dump2rom.c`, `src/mkcard.c` to `"rb"`/`"wb"` and closed all `FILE *` handles cleanly.
  - Added `x48_core_cold_reset()`, `x48_core_load_rom()` (releasing keys + resetting PI-DPLL), `x48_core_{get,set}_throttle()`, and `x48_core_get_version()` in `src/core/core_input.c`.
- **Result (Outcome):**
  - `libx48core.a` compiles with **`0` warnings** across GCC 16, FreeBSD Clang, and MinGW-w64.
  - Real-time clock (`-40 SF`) live-verified at **0.0 s drift** against host wall clock on Linux, FreeBSD 15.1, and Windows 11.
  - Binary ROM/RAM load & state save/resume verified intact on Windows 11, Linux, and FreeBSD.

---

## 3. 🎨 Zone 3A Modular Vala GTK3 UI, Global Menu, ROM Manager, 3D Keycaps & Frameless Contract (`src/frontend/gtk3/`)

- **Why (Problem / Root Cause):**
  1. Monolithic `frontend_gtk3.c` (833 L) mixed rendering, settings, dialogs, and window lifecycle in one C file.
  2. **Wayland Frameless Bug (`FE-001`):** GTK 3.24.52 forgets `!priv->decorated` when announcing CSD/SSD on Wayland, and KDE Plasma 6 sessions with `libgtk-nocsd.so.0` preloaded ignored `gtk_window_set_decorated(FALSE)`; fake `gtk_window_set_titlebar()` hacks caused resize shrink loops.
  3. **Resize Jitter & Win32 Maximize Collapse (`FE-002`, `WIN-003`):** Async `window.resize()` in `configure-event` fought KWin drags, while combining `GDK_HINT_MAX_SIZE` + `GDK_HINT_ASPECT` collapsed Win32 `WM_GETMINMAXINFO` Maximize to `240×483`.
  4. **First-Run Onboarding & Missing Windows Icon (`WIN-004`):** Users without a local ROM dump needed guided download/import, and Windows lacks a `hicolor` SVG theme for window/About icons.
- **How (Technical Implementation):**
  - Replaced `frontend_gtk3.c` with modular **Vala** files + thin ISO C11 bridge:
    - `XWay48Frontend.vala` (753 L): `Gtk.Application` + `Gtk.ApplicationWindow` + `GLib.Menu` Global Menu (`File | Edit | View | Help`), live frameless toggle via official `gdk_wayland_window_announce_csd/ssd()` (`#ifdef GDK_WINDOWING_WAYLAND`), `MIN_SIZE | ASPECT` geometry hints (zero `MAX_SIZE`, zero async `window.resize()`), multi-size in-memory icon list (`16/32/48/128`), Smart Hybrid keyboard, clipboard, and DnD ROM/ZIP import.
    - `FaceplateView.vala` (446 L): Subtle 3D sculpted keycaps (base skirt, drop shadow, vertical bevel gradient, press depression), balanced `6.0 pt` dual shift legends (preventing label collision on Windows fonts), `CAIRO_FILTER_NEAREST` LCD, inverse hit-testing, bezel drag-to-move, and LCD right-click frameless toggle.
    - `RomManager.vala` (360 L): `<data_dir>/roms/` library, First-Run Setup Wizard (*Download from hpcalc.org…* `gxrom-r.zip` & `sxrom-j.zip` + *Import Local File…*), and dynamic `File → Switch ROM ▸` submenu routing downloads/extractions through Zone 2 `X48Hal.download_file()` / `extract_zip()`.
    - `Settings.vala` (67 L): Persists `frameless`, `throttle`, `mute_beeper`, and window geometry in `settings.ini`.
    - `AboutDialog.vala` (357 L): 3-Tab About Dialog (`About | Credits | License`) driven by root `VERSION` with in-memory Cairo logo.
    - `vapi/x48_hal.vapi` & `x48_faceplate_data.{h,c}`: Pure Vala/C11 ABI bridge + `x48_native_render_app_icon(size)` + `x48_native_set_wayland_decor()`.
- **Result (Outcome):**
  - Single 100% OS-agnostic UI compiled identically across all 7 platforms (**Gate 4 GREEN**); smooth 1:2 resize and working Maximize verified on Linux KWin, FreeBSD 15.1, and Windows 11; frameless toggle works live even under `libgtk-nocsd.so.0`; both `hpcalc.org` auto-install and local `.rom`/`.zip` import live-verified.

---

## 4. 🔌 Zone 3B / 3C / 3D OS Drivers, 3-OS Builders & Windows AV Hygiene (`hal/`, `builders/`)

- **Why (Problem / Root Cause):**
  1. **Linux & FreeBSD Package Conflicts (`CORE-004`):** Packaging `/usr/bin/checkrom` conflicted with Debian's classic `x48` package.
  2. **Windows `gspawn-win64-helper.exe` & Norton Heuristics (`WIN-002`, `WIN-004`):** GLib's `Process.spawn_sync` required external `gspawn-win64-helper.exe` (absent in a Zero-DLL monolith); launching `CreateProcessA` / `powershell.exe` / `taskkill /F` and compressing NSIS with `/SOLID lzma` triggered AV heuristics (`Heur.AdvML`); missing Per-Monitor V2 manifest caused DPI virtualization on Windows 11.
- **How (Technical Implementation):**
  - **Linux (`hal/Linux/`, `builders/linux/`):** `audio_linux.c` (`libpulse-simple` SPSC ring), `serial_linux.c` (Unix98 `/dev/ptmx`), `runtime_linux.c` (`nanosleep`, `fork`/`execvp` `curl`/`wget` + `unzip`/`tar`); `BuildBin.sh`, `BuildDeb.sh`, `BuildRpm.sh` with `xway48-{checkrom,dump2rom,mkcard}` namespacing and Gate 1–5 enforcement.
  - **FreeBSD (`hal/BSD/`, `builders/bsd/`):** `audio_bsd.c` (native OSS `/dev/dsp`), `serial_bsd.c` (`posix_openpt` + `ptsname`), `runtime_bsd.c` (`nanosleep`, `fork`/`execvp` `fetch`/`curl` + `unzip`/`tar`); strictly POSIX `/bin/sh` `BuildBsd.sh` + `BuildPkg.sh` with Gate 1–5 enforcement and zero `/proc`/`/sys`.
  - **Windows (`hal/Windows/`, `builders/windows/`):**
    - `audio_win32.c` (WinMM SPSC ring with overflow-safe QPC `now_us()`), `serial_win32.c`, `runtime_win32.c` (`QueryPerformanceCounter`, balanced `timeBeginPeriod(1)`/`atexit(timeEndPeriod(1))`, **native in-process `WinHTTP` with Win 7 TLS 1.2 option + in-process `zlib` ZIP extractor — zero child processes**, `g_libintl_*` static bridge).
    - Added `hal/Windows/xway48.manifest` (Per-Monitor V2 HiDPI + UTF-8 + Win 7–11) and `hal/Windows/xway48.rc` (7-res `xway48.ico` `101 ICON` + `VS_VERSION_INFO`) compiled via `x86_64-w64-mingw32-windres`.
    - Updated `BuildWin.sh` (static C++ link + Gate 1–4 + Gate 6 Zero-DLL allowlist) and `BuildNsis.sh` (`SetCompressor zlib`, zero `taskkill /F`, `MUI_ICON`, `DisplayIcon`, `App Paths\xway48.exe`, `SHChangeNotify`).
- **Result (Outcome):**
  - **Linux (`build/linux/`):** `xway48_0.0.3_amd64.deb` & `xway48-0.0.3-1.x86_64.rpm` — **Gates 1–5 GREEN** (`0` `libX11`).
  - **Windows (`build/windows/`):** `xway48.exe` (`20 MB`) & `XWay48-0.0.3-Setup.exe` (`8.3 MB`) — **Gates 1–4 & Gate 6 Zero-DLL GREEN** (`25` evergreen stock `System32` OS DLLs only, `0` child processes); PE `.rsrc` (`375,808 B`, `RT_ICON`/`RT_GROUP_ICON`/`RT_VERSION`/`RT_MANIFEST`) byte-matched and icon verified on Windows 11.
  - **FreeBSD (`build/bsd/`):** Verified native build on FreeBSD 15.1 VM (`0` warnings, **Gates 1–5 GREEN**; `0.0.3` `.pkg` rebuild pending VM power-on).

---

## 5. 📋 ISA-88 Governance, Purity Firewall & Documentation Sync

- **Why (Problem / Root Cause):**
  - Enforcing strict UTF-8 / LF encoding, automated pre-compile HAL boundary checks, and 1:1 versioned specifications prevents cross-OS line-ending corruption and documentation drift before entering formal 7-platform FAT.
- **How (Technical Implementation):**
  - Added root `VERSION` (Single Source of Truth = `0.0.3`), `.gitattributes` (`UTF-8` + `LF`), unified 6-Gate HAL Purity Firewall across all 3 OS builders, full 1:1 `Changelogs/CHANGELOG_v0.0.{0,1,2,3}.md`, 7-platform `FAT/2026-11-28 FAT 0.0.3.txt` (`140` tests `[  ]`), updated `FAT/XWAY48_LIFETIME_BUG_REGISTER.md`, `README.md` (with SignPath Foundation *Code Signing Policy*), `Documentation/USER_GUIDE.md`, and all 7 `Documentation/Architecture/*.md` MOC specs.
- **Result (Outcome):**
  - 100% audit-ready ISA-88 baseline prepared for M4 7-platform FAT qualification and future free public Authenticode code signing via **SignPath Foundation**.
