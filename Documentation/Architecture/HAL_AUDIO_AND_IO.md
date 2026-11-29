# 🔊 XWAY48 AUDIO, SERIAL & RUNTIME I/O HAL SPECIFICATION (`HAL_AUDIO_AND_IO`)

> **Canonical Specification for Zone 2 Contracts `x48_audio_hal.h`, `x48_serial_hal.h` & `x48_runtime_hal.h` Across Linux, FreeBSD & Windows**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-IO-004` • **Revision `2.5`** (`2026-11-29` • `MOC-0.0.4-TIME-001` — Single Synchronized Saturn Clock `saturn_ns` in `x48_hal_audio_set_level`, Pure 1-Channel Mono Across All 3 OSes, OSS Negotiated Channel/Rate Check & Win7–11 QPC-Interpolated `x48_hal_wall_time`)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [SATURN_CORE_ENGINE.md](SATURN_CORE_ENGINE.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)

---

## 📌 Table of Contents

1. [HP 48 Beeper Audio Architecture (`x48_audio_hal.h`)](#1-hp-48-beeper-audio-architecture-x48_audio_halh)
2. [Cross-Platform Storage & 100% Read-Only `~/.hp48/` Migration (`x48_runtime_hal.h`)](#2-cross-platform-storage--100-read-only-hp48-migration-x48_runtime_halh)
3. [Wire & IR Serial Link Architecture (`x48_serial_hal.h`)](#3-wire--ir-serial-link-architecture-x48_serial_halh)
4. [Complete 3-OS Link-Seam Equivalence Matrix (`Linux` ⟷ `FreeBSD` ⟷ `Windows`)](#4-complete-3-os-link-seam-equivalence-matrix-linux--freebsd--windows)

---

## 1. HP 48 Beeper Audio Architecture (`x48_audio_hal.h`)

On real HP 48 hardware, the ROM `BEEP` routine bit-bangs bit 3 of Saturn register `OUT[2]` (`saturn.OUT[2] & 0x8`). To guarantee **zero audio latency stalls on the Saturn CPU thread**, all 3 OS drivers share an identical lock-free single-producer / single-consumer (SPSC) ring-buffer design:

```mermaid
flowchart LR
    subgraph CORE ["⚙️ Zone 1: Saturn CPU Thread (emulate.c)"]
        CLK["500 Hz PI-DPLL Synchronized Clock (saturn_clock_ns)"] --> OUT["OUT=C Opcode: bit 3 edge detected"]
        OUT -->|"x48_hal_audio_set_level(0|1, saturn_ns)"| RING["Lock-Free Atomic SPSC Ring Buffer (4096 edges: saturn_ns + host_ns + level)"]
        SH["SHUTDN Entry"] -->|"x48_hal_audio_end_note()"| RING
    end

    subgraph WORKER ["🔊 Zone 3B/3C/3D: Dedicated Mono Audio Worker Thread"]
        RING -->|"Coalesces Saturn-time edges to end_note / 250 ms"| SYNTH["Continuous-Phase Mono Synthesizer (60..8000 Hz, 2 ms soft ramp, 44.1 kHz 1-ch S16LE)"]
        SYNTH -->|"Linux: hal/Linux/audio_linux.c"| PA["libpulse-simple 1-ch Mono (pa_buffer_attr + drain on end_note)"]
        SYNTH -->|"FreeBSD: hal/BSD/audio_bsd.c"| OSS["Native FreeBSD OSS /dev/dsp (1-ch Mono + ioctl rate/ch verification)"]
        SYNTH -->|"Windows: hal/Windows/audio_win32.c"| WINMM["Win32 WinMM persistent waveOut (44.1 kHz 1-ch Mono PCM)"]
    end
```

- **Graceful Degradation:** If no audio daemon or `/dev/dsp` is present (e.g. headless CI or VM without sound), `x48_hal_audio_init()` silently enters no-op mode with zero errors.
- **Live Mute Toggle:** `x48_hal_audio_set_muted(bool)` flips an `atomic_bool` checked before enqueuing or playing.

---

## 2. Cross-Platform Storage & 100% Read-Only `~/.hp48/` Migration (`x48_runtime_hal.h`)

```mermaid
flowchart TD
    START["Startup: x48_resolve_state_dir()"] --> CLI{"--home {dir} passed on CLI?"}
    CLI -->|"Yes"| USE_CLI["Use explicit --home path"]
    CLI -->|"No"| DEFAULT["Query x48_fe_get_default_data_dir(): Linux/BSD ~/.local/share/xway48 • Windows %LOCALAPPDATA%/xway48"]
    DEFAULT --> HAS_ROM{"Target dir already has 'rom'?"}
    HAS_ROM -->|"Yes"| READY["Load state from target dir"]
    HAS_ROM -->|"No"| CHECK_LEG{"Legacy ~/.hp48/rom exists? (via x48_hal_get_legacy_hp48_dir)"}
    CHECK_LEG -->|"Yes"| MIG["100% READ-ONLY COPY: rom, hp48, ram, port1, port2 -> Target Dir (NEVER modifies ~/.hp48/)"]
    MIG --> READY
    CHECK_LEG -->|"No"| PICK["First Run: x48_fe_prompt_rom_file() (GtkFileChooserNative) -> Initialize & Save to Target Dir"]
    PICK --> READY
```

> [!IMPORTANT]
> **100% READ-ONLY GUARANTEE ON `~/.hp48/`:**  
> Legacy `~/.hp48/` is opened strictly with `"rb"`. XWay48 **never** writes, renames, moves, or deletes any file inside `~/.hp48/`, preserving full side-by-side compatibility for users who still run classic `x48`.

---

## 3. Wire & IR Serial Link Architecture (`x48_serial_hal.h`)

- **Zone 2 Seam (`x48_serial_hal.h`):** Exposes `x48_hal_serial_init()`, `x48_hal_serial_baud(int)`, `x48_hal_serial_transmit()`, and `x48_hal_serial_receive()` so Zone 1 (`device.c`, `init.c`, `actions.c`) never includes `<termios.h>`, `<sys/ioctl.h>`, or `/dev/ptmx`.
- **Zone 3B Linux (`hal/Linux/serial_linux.c`):** Unix98 PTY (`/dev/ptmx`, `grantpt`, `unlockpt`, `ptsname_r`) + optional serial device (`--serial --line /dev/ttyS0`).
- **Zone 3C FreeBSD (`hal/BSD/serial_bsd.c`):** Standard POSIX `posix_openpt(O_RDWR | O_NOCTTY)` + `grantpt` + `unlockpt` + `ptsname()` (zero Linux-only `ptsname_r` assumptions).
- **Zone 3D Windows (`hal/Windows/serial_win32.c`):** Clean non-blocking stub (future Named Pipe `\\.\pipe\xway48-wire` / COM port bridge).

---

## 4. Complete 3-OS Link-Seam Equivalence Matrix (`Linux` ⟷ `FreeBSD` ⟷ `Windows`)

| # | Zone 2 Contract Symbol | 🐧 `hal/Linux/` (Zone 3B) | 😈 `hal/BSD/` (Zone 3C) | 🪟 `hal/Windows/` (Zone 3D) |
| :---: | :--- | :--- | :--- | :--- |
| 1 | `x48_hal_audio_init` / `shutdown` | `pa_simple_new` 1-ch Mono (PipeWire/Pulse) | `open("/dev/dsp")` + OSS `ioctl` 1-ch Mono (verified) | Persistent `waveOutOpen` 1-ch Mono (`WINMM.DLL`) |
| 2 | `x48_hal_audio_set_level` / `end_note` | Atomic ring push with synchronized `saturn_ns` + `end_note` | Atomic ring push with synchronized `saturn_ns` + `end_note` | Atomic ring push with synchronized `saturn_ns` + `end_note` |
| 3 | `x48_hal_serial_init` | `/dev/ptmx` + `ptsname_r` | `posix_openpt` + `ptsname` | Clean no-op / Win32 Named Pipe |
| 4 | `x48_hal_monotonic_ns` | `clock_gettime(CLOCK_MONOTONIC)` | `clock_gettime(CLOCK_MONOTONIC)` | `QueryPerformanceCounter` |
| 5 | `x48_hal_wall_time` | `gettimeofday()` (~1 µs) | `gettimeofday()` (~1 µs) | QPC-interpolated `GetSystemTimeAsFileTime()` (~1 µs, Win7–11 evergreen) |
| 6 | `x48_hal_mkdir_p` | POSIX `mkdir(dir, 0755)` | POSIX `mkdir(dir, 0755)` | Win32 `_mkdir(dir)` (handles `/` and `\`) |
| 7 | `x48_hal_get_legacy_hp48_dir` | `$HOME/.hp48` | `$HOME/.hp48` | `%USERPROFILE%\.hp48` (or none) |
| 8 | `x48_hal_install_quit_signals` | `sigaction(SIGINT/SIGTERM)` + `SIGPIPE=IGN` | `sigaction(SIGINT/SIGTERM)` + `SIGPIPE=IGN` | `signal(SIGINT/SIGTERM)` |
| 9 | `x48_hal_sleep_ns` | `nanosleep()` | `nanosleep()` | `timeBeginPeriod(1)` + `Sleep()` |
| 10 | `x48_hal_download_file` | `fork`/`execvp` (`curl` / `wget`) | `fork`/`execvp` (`fetch` / `curl`) | Native in-process **`WinHTTP`** (`WINHTTP.DLL`, zero child processes) |
| 11 | `x48_hal_extract_zip` | `fork`/`execvp` (`unzip` / `tar`) | `fork`/`execvp` (`unzip` / `tar`) | Native in-process **`zlib`** (`inflateInit2`, zero child processes) |
| 12 | `x48_hal_acquire_single_instance` / `release_single_instance` | Kernel `flock(LOCK_EX \| LOCK_NB)` on `${XDG_RUNTIME_DIR:-/tmp}/xway48-<uid>.lock` (zero `/proc`) | Kernel `flock(LOCK_EX \| LOCK_NB)` on `${XDG_RUNTIME_DIR:-/tmp}/xway48-<uid>.lock` (zero `/proc`, zero `/sys`) | `CreateMutexW(L"Local\\XWay48_SingleInstance")` + `EnumWindows`/`ShowWindow`/`SetForegroundWindow` (`KERNEL32` + `USER32` only) |
| 13 | `x48_hal_open_uri` | Double-`fork` + `setsid()` + `execvp("xdg-open")` (fallback `gio open`, zero zombies) | Double-`fork` + `setsid()` + `execvp("xdg-open")` (fallback `gio open`, zero zombies) | `PathCreateFromUrlW()` + `ShellExecuteW(NULL, L"open", ...)` (`SHELL32` + `SHLWAPI` + `OLE32`, zero `gspawn-win64-helper.exe`) |
