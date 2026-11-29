# 🔍 X48 TO XWAY48: FORENSIC X11-TO-WAYLAND MIGRATION AUDIT

> **Baseline Forensic Assessment of Upstream `x48` (Legacy X11/Xlib HP 48 Emulator) Prior to M0 Core Isolation**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Audit Date:** `2026-11-28` • **Baseline:** Upstream `x48` (Eddie C. Dost / G. Allen Morris III) • **Target:** **XWay48** (`v0.1.0+`, GTK3 + Cairo Native Wayland)

---

## 1. Executive Summary

Upstream `x48` totals **~24,157 lines of C** across 18 `.c` files, 24 `.h` files, and 115 1-bit XBM bitmap headers (`src/bitmaps/`). Despite its 1994 X11/Xlib origins, the Saturn emulator core is remarkably well-isolated: **only 7 files** `#include <X11/...>`, and **~95% of all X11 API usage** is concentrated inside a single file (`src/x48_x11.c`, 4,468 lines).

---

## 2. File-by-File X11 Coupling Map

### A. Pure or Near-Pure Saturn Core (Zero or Minimal X11 Coupling)
- **`src/emulate.c` (2,491 L):** Calls `refresh_display()` and `GetEvent()` at lines 2420–2422.
- **`src/actions.c` (1,087 L):** Calls `update_display()`, `refresh_display()`, and `GetEvent()` inside `do_shutdown()`.
- **`src/device.c` (209 L):** Calls `update_display()`, `adjust_contrast()`, and `draw_annunc()`. Contains commented-out legacy `/dev/audio` beeper code (`saturn.OUT[2] & 0x8`).
- **`src/memory.c` (1,535 L):** Includes `x48_x11.h` unused.
- **`src/serial.c` (727 L):** Calls `ShowConnections(wire_name, ir_name)`.
- **`src/init.c` (1,818 L):** Calls `init_display()`.
- **`src/debugger.c` (2,060 L):** Calls `XCloseDisplay(dpy)` (lines 850, 1007), `exit_x48(1)` (line 1847), and display refresh hooks.
- **100% X11-Free:** `register.c`, `timer.c`, `romio.c`, `rpl.c`, `disasm.c`, `errors.c`, `dump2rom.c`, `mkcard.c`, `checkrom.c`.

### B. Legacy X11 / Xlib / XShm / Xrm Surface Layer (Targeted for Replacement)
1. **`src/x48_x11.c` (4,468 L) & `src/x48_x11.h` (149 L):** All X11 windowing (`XOpenDisplay`, `XCreateWindow`, `XShm`), 49-button SX/GX faceplate rendering, XBM blitting, `XNextEvent`, `KeySym` translation, and icon window.
2. **`src/lcd.c` (567 L):** Mixes pure Saturn LCD nibble decoding with `XCreateBitmapFromData`, `XCopyPlane`, `XClearArea`, and `XShm`.
3. **`src/resources.c` (419 L), `src/resources.h` (99 L), `src/options.h` (121 L), `src/options.c` (178 L), `src/X48.ad`:** X11 `XrmDatabase` CLI and app-default resource parser.
4. **`src/hp48_emu.h` (202 L):** Includes `<X11/Xlib.h>` solely for 3 unused globals (`dpy`, `dispW`, `gc`).
5. **`src/main.c` (265 L):** Drives 50 Hz refresh/input via `setitimer(ITIMER_REAL, 20000us)` + `SIGALRM`.

---

## 3. Build System & GCC 16.2.0 Compiler Findings

- **Legacy Build System:** GNU Autotools (`configure.ac`, `Makefile.am`) requiring `AC_PATH_XTRA`, `libX11`, `libXext`, and `xt`.
- **Latent Defects Detected on GCC 16.2.0 (`-std=gnu11 -Wall`):**
  1. `src/serial.c:179–181`: Implicit declaration errors for `grantpt()`, `unlockpt()`, `ptsname_r()` (missing `#define _GNU_SOURCE`).
  2. `src/romio.c:89`: Latent logic bug `else if (four[1] = 0x49)` (assignment instead of equality `==`).
  3. `src/init.c:1066, 1164, 1726`: `-Wpointer-sign` mismatches (`unsigned int *` vs `int *`, `short *` vs `word_16 *`).
  4. `src/rpl.c:414`: `-Wdangling-else`.
  5. `src/actions.c:583`, `src/serial.c:127`: Unused variables (`alarms`, `p`).

---

## 4. Frontend Toolkit Selection Decision

Evaluated three native Wayland options:
- **Option A:** Pure `wayland-client` + `xdg-shell` + `xkbcommon` + `libdecor`
- **Option B (SELECTED):** **`GTK3` (`gtk+-3.0`) + `Cairo`** — chosen for native Wayland support across **KWin**, **Mutter**, and **Labwc**, crisp Cairo vector/HiDPI faceplate rendering, native GTK3 dialogs/menus/clipboard/DnD, and direct architectural synergy with native Wayland GTK3/Cairo toolkits.
- **Option C:** `SDL3`

All frontend code will sit behind the frozen Zone 2 C11 HAL (`hal/Interfaces/x48_frontend.h`), keeping the Saturn core (`libx48core.a`) 100% display- and OS-agnostic.
