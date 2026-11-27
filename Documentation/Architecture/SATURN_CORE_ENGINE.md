# ⚙️ XWAY48 SATURN EMULATOR CORE SPECIFICATION (`SATURN_CORE_ENGINE`)

> **Canonical Specification for Zone 1 — The 100% Display- & OS-Agnostic HP 48 SX/GX Saturn Emulator Core**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-CORE-002` • **Revision `1.0`** (`2026-11-28` • `MOC-0.1.0-ARCH-001` Design-Before-Build)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_FRONTEND_GTK3.md](HAL_FRONTEND_GTK3.md) • [HAL_AUDIO_AND_IO.md](HAL_AUDIO_AND_IO.md)

---

## 1. Scope & Zone 1 Purity Invariant

Zone 1 (`src/core/` ➔ static archive `libx48core.a`) contains the complete HP 48SX / HP 48GX Saturn hardware emulation engine inherited from `x48` and purified of every X11, XShm, Xrm, and toolkit dependency.

**Non-Negotiable Invariant:** Every `.c` and `.h` file in `src/core/` must compile with standard C11 headers and POSIX/portable runtime primitives only — **zero** `<X11/*>`, `<gtk/*>`, `<gdk/*>`, `<cairo*>`, or `<wayland-*>` headers.

---

## 2. Core Subsystem Inventory & Decoupling Map

| Module | Files | Responsibility | M0 Decoupling Action |
| :--- | :--- | :--- | :--- |
| **Saturn CPU & MMU** | `emulate.c`, `register.c`, `memory.c`, `mmu.h`, `hp48.h`, `hp48_emu.h` | 4-bit Saturn nibble CPU, 20-bit address bus, bank switching, RAM/ROM/Port1/Port2 | Remove unused `<X11/Xlib.h>` from `hp48_emu.h` and unused `x48_x11.h` from `memory.c`; route `emulate.c` refresh/event hooks through `x48_frontend.h`. |
| **Hardware Opcodes & Devices** | `actions.c`, `device.c`, `device.h` | `SHUTDN`, interrupts, keyboard matrix (`saturn.keybuf.rows[9]`), display/contrast/annunciator dirty flags, beeper `saturn.OUT[2] & 0x8` | Replace `refresh_display()` / `GetEvent()` / `adjust_contrast()` / `draw_annunc()` with `x48_fe_*` calls; replace `pause()` + `SIGALRM` in `do_shutdown()` with `x48_fe_wait_event()`. |
| **Pure LCD Decoder** | `lcd_core.c` *(extracted from legacy `lcd.c`)* | Reads Saturn VRAM (`disp_start`, `menu_start`, `offset`, `lines`, `nibs_per_line`) into a canonical `131×64` pixel array + 6-bit annunciator mask + 5-bit contrast | Excises all `Pixmap`, `XCreateBitmapFromData`, `XCopyPlane`, `XClearArea`, and `XShm` code; emits `x48_lcd_state_t` to `x48_fe_present_lcd()`. |
| **Timers & Pacing** | `timer.c`, `timer.h` | Saturn T1 (16 Hz) & T2 (8192 Hz) hardware counters + host RTC sync | Already X11-free; replace `setitimer(SIGALRM)` frame pacing with monotonic clock (`CLOCK_MONOTONIC`) 50/60 Hz cadence. |
| **ROM & State Persistence** | `init.c`, `romio.c`, `romio.h` | SX/GX ROM detection & nibble unpacking; state (`hp48`), `ram`, `port1`, `port2` load/save | Fix latent bug in `romio.c:89` (`four[1] = 0x49` ➔ `==`); fix `-Wpointer-sign` warnings in `init.c`; delegate base directory resolution to XDG helper (`HAL_AUDIO_AND_IO.md`). |
| **CLI Options** | `cli_options.c`, `cli_options.h` *(replaces `resources.c`/`options.h`)* | Standard `getopt_long()` CLI flags (`--rom`, `--home`, `--initialize`, `--reset`, `--serial`, `--line`, `--terminal`, `--debug`, `--throttle`, `--verbose`, `--quiet`, `--version`, `--help`) | Eliminates `XrmDatabase` (`X11/Xresource.h`) completely. |
| **Serial, RPL & Debugger** | `serial.c`, `rpl.c`, `disasm.c`, `debugger.c`, `errors.c` | Wire/IR PTY serial, RPL stack inspection, Saturn disassembler, interactive CLI debugger | Add `#define _GNU_SOURCE` in `serial.c` (GCC 16 `grantpt`/`unlockpt`/`ptsname_r`); route `ShowConnections`, `XCloseDisplay`, and `exit_x48` through `x48_frontend.h`; fix `-Wdangling-else` in `rpl.c`. |
| **Standalone Utilities** | `dump2rom.c`, `mkcard.c`, `checkrom.c` | CLI tools for ROM conversion, RAM card creation, and ROM checksum verification | Built directly by Meson alongside `xway48` with 0 warnings. |

---

## 3. Pure LCD Framebuffer Contract (`lcd_core.c`)

The HP 48 LCD hardware is **131 columns × 64 rows** monochrome (with hardware contrast `0..31`) plus **6 top annunciators**:

- **Main Display Region (`rows 0 .. display.lines`):** Reads `NIBBLES_PER_ROW` (34 nibbles = 136 bits, shifted left by `display.offset` = `0..7` bits, clipped to `131` pixels) from `display.disp_start` with stride `display.nibs_per_line`.
- **Menu Region (`rows display.lines+1 .. 63`):** Reads `34` nibbles/row from `display.menu_start` with zero horizontal bit-offset.
- **Annunciators (`display.annunc`):** 6 bits — `ANN_LEFT` (0x81), `ANN_RIGHT` (0x82), `ANN_ALPHA` (0x84), `ANN_BATTERY` (0x88), `ANN_BUSY` (0x90), `ANN_IO` (0xa0).
- **Output:** `lcd_core.c` populates `x48_lcd_state_t` (`uint8_t pixels[64][131]`, `annunciators`, `contrast`, `display_on`, `dirty`) and calls `x48_fe_present_lcd(&lcd_state)`. The Core never knows how pixels are scaled, colored, or composited.

---

## 4. Event Loop & Sleep Model (Zero `SIGALRM` Hazards)

Legacy `x48` armed `setitimer(ITIMER_REAL, 20000us)` to raise `SIGALRM` 50 times/second, setting `got_alarm = 1` and waking `pause()` in `do_shutdown()`. On modern Linux/Wayland/GTK3:
- Async signals (`SIGALRM`) can interrupt GTK/Wayland/PulseAudio syscalls and cause `EINTR` or non-async-signal-safe crashes.
- **XWay48 Model:** The Saturn emulator runs in cooperative time-slices driven by a `CLOCK_MONOTONIC` deadline (or dedicated Core worker / GLib main-context integration):
  - When CPU is **running**: `emulate.c:schedule()` checks elapsed monotonic time every N instructions; every ~16–20 ms it flushes `lcd_core` if dirty and calls `x48_fe_poll_events()`.
  - When CPU is in **`SHUTDN` (idle)**: `do_shutdown()` calls `x48_fe_wait_event(20)` (blocking cleanly on GTK/Wayland event fd with a 20 ms timeout so T1/T2 timers stay accurate at ~0% CPU usage).
  - Pressing any HP 48 key calls `x48_core_key_event(button_id, pressed)`, updates `saturn.keybuf.rows[0..8]`, triggers `do_kbd_int()`, and wakes `do_shutdown()` immediately.

---

## 5. GCC 16 / C11 Modernization Checklist (M0)

1. Compile with `-std=gnu11 -Wall -Wextra` (0 warnings).
2. Fix [src/romio.c](file:///home/sergio/Others/xway48/xway48/src/romio.c#L89): `else if (four[1] == 0x49)`.
3. Fix [src/serial.c](file:///home/sergio/Others/xway48/xway48/src/serial.c): `#define _GNU_SOURCE` before `<stdlib.h>` for `grantpt`/`unlockpt`/`ptsname_r`.
4. Fix signed/unsigned pointer mismatches in `init.c` (`rom_size`, `bank_switch`) and dangling `else` in `rpl.c`.
5. Keep K&R legacy `#ifdef __FunctionProto__` harmless or gradually prune only on touched functions to keep diffs minimal and auditable.
