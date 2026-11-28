# XWay48 V0.0.1 (M1 — Saturn Core X11 Excision, GCC 16 Fixes & First Native Wayland Live LCD) Detailed Technical Changelog

> [!NOTE]
> **⚙️ ISA-88 MILESTONE: `v0.0.1` (M1 — Commit `672c14f`, `2026-11-28`, `22` files changed, `+1,415 / -158` lines)**  
> Excised every `<X11/*>` dependency from the Saturn emulator core into static `libx48core.a`, replaced Autotools with Meson/Ninja, resolved all GCC 16.2.0 build blockers and 3 critical runtime defects (`0.6.4` state version collision, Port 1/2 NULL crash, 50× fast clock), and achieved the first live native Wayland HP 48SX/48GX boot with zero `libX11` linkage.

Release Series: **V0.0.x Series (M0–M3 Architecture & Multi-OS Bring-Up)**  
Current Milestone: **V0.0.1 (`M1` — Core Isolation & First Native Wayland Live LCD)**  
Status: **CONCLUDED (`672c14f`)**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) (`DOC-ARCH-CORE-002`)
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003`)

---

## 1. ⚙️ Zone 1 Core Isolation, Pure LCD Decoder & Meson/Ninja Build (`meson.build`, `src/core/`)

- **Why (Problem / Root Cause):**
  - Upstream `x48` mixed Xlib calls (`XCreateBitmapFromData`, `XCopyPlane`, `XNextEvent`, `XrmDatabase`) directly inside `src/lcd.c`, `src/emulate.c`, `src/actions.c`, `src/device.c`, `src/debugger.c`, `src/main.c`, and `src/hp48_emu.h`, making it impossible to compile a Wayland-native or multi-OS binary.
  - Legacy `setitimer(ITIMER_REAL)` + `SIGALRM` + `pause()` caused signal-safety hazards and conflicted with GLib/GTK main-loop event dispatch.
- **How (Technical Implementation):**
  - **Build System (`meson.build`, 136 L):** Created a clean Meson/Ninja build compiling Zone 1 into static `libx48core.a` (with zero GUI include paths), building standalone X11-free CLI utilities (`dump2rom`, `mkcard`, `checkrom`), and linking the native Wayland `xway48` executable against `gtk+-3.0`, `cairo`, and `pangocairo`.
  - **Zone 2 Boundary Contract (`hal/Interfaces/x48_frontend.h`, 63 L):** Defined the pure ISO C11 display/input DTO (`x48_lcd_state_t`: `131×64` pixel buffer, 6 normalized annunciator bits, contrast `0..31`, `display_on`, `dirty`) and lifecycle seams (`x48_fe_init`, `x48_fe_present_lcd`, `x48_fe_poll_events`, `x48_fe_wait_event`, `x48_fe_shutdown`, `x48_core_key_event`, `x48_core_release_all_keys`).
  - **Pure LCD Decoder (`src/core/lcd_core.c`, 228 L):** Replaced X11 `src/lcd.c` with a 100% RAM-only nibble unpacker for main display (`display.lines`, `display.offset 0..7`) and menu softkeys (`display.menu_start`), decoupling hot VRAM writes (`disp_draw_nibble`, `menu_draw_nibble`) from ~50 Hz UI presentation (`lcd_core_present_if_dirty`).
  - **49-Key Matrix & Portable CLI (`src/core/core_input.c` 88 L, `src/core/cli_options.{c,h}` 177 L, `src/main_xway48.c` 93 L):** Replaced X11 `XrmDatabase` with `getopt_long` (`--rom`, `--home`, `--initialize`, `--reset`, `--serial`, `--line`, `--terminal`, `--throttle`, `--debug`, `--verbose`, `--quiet`, `--version`, `--help`) and eliminated `SIGALRM`/`pause()` in favor of `clock_gettime(CLOCK_MONOTONIC)` + cooperative `x48_fe_wait_event(20)`.
  - **X11 Excision (`src/hp48_emu.h`, `src/resources.h`, `src/emulate.c`, `src/actions.c`, `src/device.c`, `src/debugger.c`, `src/init.c`, `src/serial.c`):** Removed all `<X11/*>` includes and legacy X11 display hooks.
- **Result (Outcome):**
  - `libx48core.a` compiles with `0` X11 headers and `0` GUI toolkit headers; `ldd`/`readelf -d` on `xway48` confirms **`0` `libX11` / `libXext` direct linkage**, and idle CPU usage in `SHUTDN` drops near `0%`.

---

## 2. 🐛 Upstream GCC 16 Blockers & Critical Runtime Defect Fixes

- **Why (Problem / Root Cause):**
  1. `UPSTREAM-001` (`src/romio.c:89`): `else if (four[1] = 0x49)` performed assignment instead of equality comparison, corrupting ROM type detection.
  2. `UPSTREAM-002` (`src/serial.c`): Missing `_GNU_SOURCE` caused implicit-declaration errors for `grantpt`/`unlockpt`/`ptsname_r` under GCC 16 `-std=gnu11`.
  3. `UPSTREAM-003` (`src/init.c`, `src/rpl.c`, `src/checkrom.c`, `src/timer.c`): GCC 16 warnings (`-Wpointer-sign`, `-Wdangling-else`) and 32-bit `abs()` truncation on 64-bit `word_64 adj_time`.
  4. `CORE-001` (`src/actions.c:do_shutdown`): Overwriting `set_t1 = saturn.timer1` inside `SHUTDN` while `ticks.t1_ticks` was cumulative caused Timer 1 to tick **~50× too fast** (calculator clock racing wildly ahead of real time).
  5. `CORE-002` (`src/init.c`): Stamping saved state files with XWay48's app version (`0.0.1` / `0.1.0` < `0.4.0`) caused `read_files()` to misparse modern states as legacy 1994 `0.3.x` binary structs, breaking state save/resume and classic `x48` interoperability.
  6. `CORE-003` (`src/memory.c`): Cold `--initialize` boots leave `saturn.port1` and `saturn.port2` as `NULL`; unguarded SX/GX memory read/write/CRC paths immediately SIGSEGV'd.
- **How (Technical Implementation):**
  - Fixed `four[1] == 0x49` in `src/romio.c`, added `_GNU_SOURCE` in `src/serial.c`, switched `timer.c` to `llabs((long long)adj_time)`, preserved `set_t1` as an invariant in `src/actions.c`, decoupled `X48_STATE_VER = 0.6.4` in `src/init.c`, and added NULL-guards across all `saturn.port1`/`port2` SX/GX paths in `src/memory.c`.
- **Result (Outcome):**
  - Clean `0`-error compilation on GCC 16.2.0; cold `--initialize` boot works without crashes; saved states remain 100% binary-compatible with classic `x48 (0.6.4)`; 50× fast-clock bug eliminated.

---

## 3. 🎨 First Native Wayland GTK3 + Cairo Live LCD (`src/frontend/gtk3/frontend_gtk3.c`, 460 L)

- **Why (Problem / Root Cause):**
  - Needed an immediate vertical slice to verify live Saturn CPU execution, LCD pixel rendering, annunciators, and keyboard input natively on Wayland before building the full 49-button faceplate.
- **How (Technical Implementation):**
  - Implemented `src/frontend/gtk3/frontend_gtk3.c` using `GtkDrawingArea`, `CAIRO_FORMAT_RGB24` + `CAIRO_FILTER_NEAREST` for razor-sharp `131×64` LCD scaling, 6 XBM annunciator A8 Cairo masks, Smart Hybrid PC keyboard mapping (keeping PC `Shift` pure for international layouts), and `focus-out-event` stuck-key release.
- **Result (Outcome):**
  - First live native Wayland HP 48SX/48GX boot verified on KDE Plasma 6 (KWin) with crisp LCD, working RPL stack arithmetic, and zero XWayland fallback.
