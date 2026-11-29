# ⚙️ XWAY48 SATURN EMULATOR CORE SPECIFICATION (`SATURN_CORE_ENGINE`)

> **Canonical Specification for Zone 1 — The 100% OS- & Display-Agnostic HP 48SX/48GX Saturn Emulator Core (`src/core/` ➔ `libx48core.a`)**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-CORE-002` • **Revision `2.3`** (`2026-11-29` • `MOC-0.0.4-TIME-001` — Unified Single Synchronized Saturn Clock, 500 Hz PI-DPLL, Exact 8192 Hz T2 / 16 Hz T1 Derivation, Deterministic End-of-Period & PLL-Lock Flags, Pure `x48_hal_wall_time()` in `timer.c`)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_FRONTEND_GTK3.md](HAL_FRONTEND_GTK3.md) • [HAL_AUDIO_AND_IO.md](HAL_AUDIO_AND_IO.md)

---

## 📌 Table of Contents

1. [Zone 1 Purity Invariant & Core Architecture Diagram](#1-zone-1-purity-invariant--core-architecture-diagram)
2. [Core Subsystem Inventory & OS-Leak Purification Map](#2-core-subsystem-inventory--os-leak-purification-map)
3. [Pure LCD Framebuffer Decoder (`lcd_core.c`)](#3-pure-lcd-framebuffer-decoder-lcd_corec)
4. [CPU Execution & `SHUTDN` Wake-Up State Machine (Zero `SIGALRM`)](#4-cpu-execution--shutdn-wake-up-state-machine-zero-sigalrm)
5. [Memory Safety, State File Compatibility (`0.6.4`) & GCC 16 Hygiene](#5-memory-safety-state-file-compatibility-064--gcc-16-hygiene)

---

## 1. Zone 1 Purity Invariant & Core Architecture Diagram

Zone 1 (`libx48core.a`) encapsulates the entire HP 48SX (32 KB RAM) and HP 48GX (128 KB RAM, bank-switched Port 1/2) Saturn hardware engine. It compiles **identically** on Linux, FreeBSD, and Windows with **zero** GUI, X11, audio-daemon, PTY, or OS-kernel headers.

```mermaid
flowchart TD
    subgraph ZONE1 ["⚙️ ZONE 1: libx48core.a (100% OS- & Display-Agnostic C11)"]
        direction TB
        MAIN["main_xway48.c (CLI parse • init_emulator • emulate loop • clean exit_emulator)"]
        EMU["emulate.c + register.c (4-bit Saturn ALU • Opcode Fetch • OUT=C Beeper Edge)"]
        ACT["actions.c (do_in • do_shutdown • do_kbd_int • Interrupt Controller)"]
        MEM["memory.c (20-bit MMU • SX/GX Bank Switching • NULL-Guarded Port1/Port2)"]
        DEV["device.c (MMIO Dirty Flags: Display, Contrast, Annunc, Baud, T1/T2)"]
        LCD["lcd_core.c (VRAM Nibble Decoder -> 131x64 pixels + 6 Annunciators + Contrast)"]
        TMR["timer.c (T1 16 Hz • T2 8192 Hz • Host RTC Sync)"]
        PERS["init.c + romio.c + config_paths.c (ROM Unpack • 0.6.4 Binary State • Read-Only ~/.hp48 Migration)"]
        INP["core_input.c (49-Key Saturn Matrix • Save/Reset/Stack-Top Helpers)"]
        DBG["rpl.c + disasm.c + debugger.c (RPL Stack Decoder • Disassembler)"]

        MAIN --> EMU
        EMU <--> ACT
        EMU <--> MEM
        EMU --> DEV
        DEV --> LCD
        DEV --> TMR
        MEM --> LCD
        MAIN --> PERS
        INP --> ACT
        INP --> DBG
    end

    subgraph ZONE2 ["🔀 ZONE 2: hal/Interfaces/ (4 Pure C11 Boundary Translators)"]
        direction LR
        D_HAL["x48_display_hal.h"]
        A_HAL["x48_audio_hal.h"]
        S_HAL["x48_serial_hal.h"]
        R_HAL["x48_runtime_hal.h"]
    end

    LCD ==>|"x48_fe_present_lcd()"| D_HAL
    ACT ==>|"x48_fe_wait_event(20) / poll"| D_HAL
    EMU ==>|"x48_hal_audio_set_level()"| A_HAL
    DEV ==>|"x48_hal_serial_*()"| S_HAL
    TMR ==>|"x48_hal_wall_time()"| R_HAL
    PERS ==>|"x48_hal_mkdir_p() / paths"| R_HAL
    EMU ==>|"x48_hal_monotonic_ns()"| R_HAL
```

---

## 2. Core Subsystem Inventory & OS-Leak Purification Map

Under **`MOC-0.0.1-HAL-001`**, all OS-specific calls inside Zone 1 have been purified into `x48_runtime_hal.h` and `x48_serial_hal.h`:

| Core File | M3 Status (`v0.0.3`) | Zone 2 Contract Used |
| :--- | :--- | :--- |
| `emulate.c` | **Purified (ISO C11)** — Single Synchronized Saturn Clock (`saturn_clock_ns`), 500 Hz (`T = 2 ms`) PI-DPLL, deterministic `x48_period_seq` & `x48_pll_locked` flags, synchronized T1/T2 | `x48_hal_monotonic_ns()`, `x48_hal_sleep_ns()`, `x48_hal_audio_set_level(level, saturn_ns)` |
| `timer.c` | **Purified (ISO C11)** — Zero `gettimeofday()`, 8192 Hz wall-clock T1/T2 lock (`0.0 s` drift), Win64 LLP64 `uint64_t`/`int32_t` safe | `x48_hal_wall_time(&sec, &usec)` |
| `config_paths.c` | **Purified (ISO C11)** — 100% read-only `~/.hp48/` migration | `x48_hal_mkdir_p()`, `x48_hal_get_legacy_hp48_dir()` |
| `init.c`, `romio.c` | **Purified (ISO C11)** — binary `"rb"`/`"wb"` + `fclose(fp)` | `x48_hal_mkdir_p()`, `x48_fe_prompt_rom_file()` |
| `main_xway48.c` | **Purified (ISO C11)** — zero `SIGALRM` / `setitimer` | `x48_hal_install_quit_signals()` |
| `serial.c` | **Purified (Zone 2 wrapper)** — PTY/OS code moved to `hal/{Linux,BSD,Windows}/serial_*.c` | `x48_serial_hal.h` |
| `debugger.c` | **Purified (ISO C11)** — `fgets()` replacing POSIX `fcntl`/`read` | Pure ISO C11 |
| `lcd_core.c`, `core_input.c`, `cli_options.c`, `memory.c`, `register.c`, `actions.c`, `device.c`, `rpl.c`, `disasm.c`, `errors.c` | **100% Pure ISO C11** | Zero OS leaks; compiled identically across Linux, FreeBSD, and Windows. |

---

## 3. Pure LCD Framebuffer Decoder (`lcd_core.c`)

```mermaid
flowchart LR
    VRAM["Saturn Memory Bus: disp_start (Main) + menu_start (Softkeys)"] -->|"read_nibble()"| DEC["lcd_core.c: Unpack 4-bit nibbles (LSB-first) with display.offset (0..7)"]
    ANN["saturn.annunc (6 Hardware Bits)"] --> NORM["normalize_annunciators() -> X48_ANN_*"]
    CON["saturn.contrast_ctrl (0..31)"] --> DTO["x48_lcd_state_t { pixels[64][131], annunciators, contrast, display_on, dirty }"]
    DEC --> DTO
    NORM --> DTO
    DTO ==>|"lcd_core_present_if_dirty()"| FE["x48_fe_present_lcd(&lcd_state)"]
```

- **Main Display (`rows 0 .. display.lines`):** Reads `34` nibbles/row (plus `2` when `display.offset > 3`), shifts left by `display.offset`, clips to `131` pixels.
- **Menu Region (`rows display.lines+1 .. 63`):** Reads `34` nibbles/row from `display.menu_start` with `0` bit offset.
- **Zero Display Calls in Hot Memory Writes:** `disp_draw_nibble()` and `menu_draw_nibble()` only flip bytes in RAM (`lcd_state.pixels[y][x]`) and set `lcd_state.dirty = true`. Presentation happens at a clean ~50 Hz cadence via `lcd_core_present_if_dirty()`.

---

## 4. CPU Execution & `SHUTDN` Wake-Up State Machine (Zero `SIGALRM`)

```mermaid
stateDiagram-v2
    [*] --> RUNNING : init_emulator() + x48_fe_init()
    RUNNING --> RUNNING : step_instruction() (every 20ms: present_if_dirty + poll_events)
    RUNNING --> SHUTDN : Saturn SHUTDN opcode (CPU idle)
    SHUTDN --> SHUTDN : interrupt_called=0 -> x48_fe_wait_event(20) -> update T1/T2
    SHUTDN --> RUNNING : Key press (do_kbd_int -> interrupt_called=1) OR Timer1/Timer2 expiry
    RUNNING --> SAVING : x48_fe_quit_requested() == true
    SHUTDN --> SAVING : x48_fe_quit_requested() == true
    SAVING --> [*] : exit_emulator() (atomic write_files) -> x48_fe_shutdown()
```

### Critical Real-Time Clock Invariant (`actions.c:do_shutdown`)
- `set_t1` stores the **initial** value of Timer 1 (`15` ticks = 1.0 s at 16 Hz) when `T1_TIMER` is restarted in `device.c`.
- `ticks.t1_ticks` is the **cumulative elapsed** 16 Hz tick count (`uint64_t` for Win64 LLP64 safety).
- Therefore `saturn.timer1 = (char)(set_t1 - (int)ticks.t1_ticks);` MUST **NEVER** overwrite `set_t1` (doing so caused the historic 50× fast-clock defect fixed in M1).
- On entry to `do_shutdown()` (and before `x48_fe_wait_event()` inside the idle loop), `device.display_touched`, `device.contrast_touched`, and `device.ann_touched` are flushed and `lcd_core_present_if_dirty()` is invoked so UI annunciators (`ALPHA`, `BUSY`) never lag behind `saturn.annunc` during `SHUTDN`.

### 4.1 Unified Single Synchronized Saturn Clock, 500 Hz PI-DPLL & Deterministic Period Flags (`MOC-0.0.4-TIME-001`)

To eliminate all competing clocks, Timer 2 calibration jumps, host-jitter audio distortion, and blind millisecond timers inside execution handshakes, XWay48 enforces a **Single Synchronized Time Domain**:

```mermaid
flowchart TD
    subgraph HOST ["⏱️ Zone 3B/3C/3D: OS Monotonic & Anchored Wall Time"]
        MONO["x48_hal_monotonic_ns (CLOCK_MONOTONIC / Win32 QPC)"]
        WALL["x48_hal_wall_time (Unix gettimeofday / Win7-11 QPC-Interpolated Wall Clock)"]
    end

    subgraph MASTER ["🎛️ Zone 1 Master Timebase: emulate.c"]
        CLK["saturn_clock_ns (GX: 10 us/instr = 100 kIPS, SX: 20 us/instr = 50 kIPS)"]
        PID["500 Hz PI-DPLL (T = 2 ms: 200 instr GX / 100 instr SX, Lock Streak >= 3 within +/-1.5 ms)"]
        FLAGS["Deterministic Loop Flags (x48_period_seq++ at End-of-Period, x48_pll_locked)"]
        CLK --> PID --> FLAGS
    end

    MONO --> PID

    subgraph CONSUMERS ["⚙️ All Subsystems Consume ONE Synchronized Clock"]
        T2["Timer 2 (Exact 8192.000 Hz fractional accumulator from saturn_clock_ns)"]
        T1["Timer 1 (Exact 16.000 Hz fractional accumulator from saturn_clock_ns)"]
        AUD["Zone 2 Audio HAL (x48_hal_audio_set_level with saturn_ns + x48_hal_audio_end_note)"]
        SH["SHUTDN Idle Loop (x48_pll_tick_idle + x48_core_mark_period + 2 ms lock / 10 ms idle)"]
        UI["Zone 3A Paste & Demo (Zero-Timer KEYSTATE/KEYBUFFER: x48_core_is_kbd_ready + x48_core_get_kbd_tail + 0x137 wakeup)"]
    end

    CLK --> T2
    CLK --> T1
    CLK --> AUD
    FLAGS --> SH
    FLAGS --> UI
    WALL -->|"Idle RTC Sync & >15 ms Stall Reconcile"| T2
    WALL -->|"Idle RTC Sync"| T1
```

- **Why One Clock Fixes Everything:**
  1. **Zero Timer 2 Boot Calibration Corruption:** During active execution (including HP 48SX/GX ROM warmstart calibration), `saturn.timer2` ticks smoothly at exact `8192.000 Hz` from `saturn_clock_ns` (no hardcoded `15`-instruction `SCHED_TIMER2` hack and no `8190`-instruction sudden wall-clock jumps). Wall-clock reconciliation in `schedule()` only intervenes in unthrottled turbo mode or after `> 15 ms` external OS stalls, while `do_shutdown()` locks the idle RTC to `x48_hal_wall_time()` (microsecond QPC-interpolated on Windows 7–11).
  2. **OS-Independent Audio Pitch:** `OUT=C` bit-3 edges carry `saturn_clock_ns` directly across Zone 2 (`x48_hal_audio_set_level(level, saturn_ns)`). Linux PipeWire, FreeBSD OSS, and Windows WinMM `waveOut` (all **pure 1-channel mono**) compute identical Hz and durations with zero OS sleep jitter.
  3. **Deterministic Loop Synchronization (`x48_period_seq` & `x48_pll_locked`):** The emulator loop increments `x48_period_seq` strictly at the end of each synchronized period (and on settled `SHUTDN` cycles). When time-critical sections of `EasterEgg.vala` enable the PI-DPLL, `x48_core_set_throttle(true)` resets the PLL and `EasterEgg` enters `WAIT_PLL_LOCK`, continuing as soon as `x48_core_is_pll_locked()` asserts (or after a hard `500 ms` stabilization timeout). Timers remain strictly outside the execution handshake (`VISUAL_HOLD` only).

---

## 5. Memory Safety, State File Compatibility (`0.6.4`) & GCC 16 Hygiene

1. **Expansion Port NULL-Guards (`memory.c`):** On cold boot (`--initialize`), `saturn.port1` and `saturn.port2` are `NULL` when no expansion card is inserted. Every SX/GX read/write/CRC path guards `saturn.port1 ? ... : 0x00` and `if (port*_is_ram && saturn.port*)` (matching real open-bus hardware).
2. **Binary State Format Compatibility (`init.c`):** Saved state files are always stamped with `X48_STATE_VER = 0.6.4` (`>= 0.4.0`), completely decoupled from XWay48's own application version (`0.0.1`, `0.1.0`, etc.), preventing `read_files()` from misinterpreting modern states as 1994 `0.3.x` structs and guaranteeing 100% binary interoperability with classic `x48`.
3. **ROM Detection & Win32 CRT Binary I/O (`romio.c`, `init.c`, `dump2rom.c`, `mkcard.c`):** Fixed upstream assignment typo `four[1] = 0x49` → `four[1] == 0x49`. All binary `fopen()` calls strictly use `"rb"` / `"wb"` (preventing Win32 CRT `0x1A` EOF truncation and `0x0A` CRLF corruption) with balanced `fclose(fp)` (preventing Windows file-locking errors on `ram`).
4. **64-Bit Timer & 500 Hz PI-DPLL Safety (`timer.c`, `emulate.c`):** Uses `llabs((long long)adj_time)` and fixed-width `uint64_t`/`int32_t` tick structs to prevent LLP64/32-bit truncation, purifies `timer.c` strictly onto `x48_hal_wall_time()`, derives active `Timer 1` (`16 Hz`) and `Timer 2` (`8192 Hz`) directly from `saturn_clock_ns`, and paces active execution via a 500 Hz (`T = 2 ms`) sleep-controlled PI-DPLL (`x48_pll_reanchor()` on `SHUTDN` wake, `x48_pll_reset()` on throttle toggle & hot ROM switch).
5. **Per-ROM Content-Hashed State Slots & Non-Destructive Snapshots (`init.c`, `core_input.c`, `main_xway48.c`):** Every ROM is hashed (FNV-1a 64-bit over unpacked nibbles) to an isolated slot `<data_dir>/states/<sx|gx>-<hash>/{hp48,ram,port1,port2}` while keeping `<data_dir>/{rom,hp48,ram}` synced to the active ROM. Switching ROMs preserves each calculator's RAM independently and resyncs `Timer 1`/`Timer 2` to live host wall clock on restore. `main_xway48.c` acquires `x48_hal_acquire_single_instance()` before `init_emulator()` so concurrent launches cannot corrupt `ram`/`hp48`. `x48_core_snapshot_{save,restore}()` provides an atomic in-RAM save/restore barrier for the non-destructive Easter Egg.
