# 🔊 XWAY48 AUDIO, SERIAL & RUNTIME I/O HAL SPECIFICATION (`HAL_AUDIO_AND_IO`)

> **Canonical Specification for Zone 2 Contracts `x48_audio_hal.h`, `x48_serial_hal.h` & `x48_runtime_hal.h` Across Linux, FreeBSD & Windows**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-IO-004` • **Revision `2.3`** (`2026-11-28` • `MOC-0.0.4-IO-003` — Added 3-OS Single-Instance Lock Contracts `x48_hal_{acquire,release}_single_instance` and Native URI Opener `x48_hal_open_uri`)  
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
        OUT["OUT=C Opcode: bit 3 edge detected"] -->|"x48_hal_audio_set_level(0|1)"| RING["Lock-Free Atomic SPSC Ring Buffer (4096 edges: ts_ns + level)"]
    end

    subgraph WORKER ["🔊 Zone 3B/3C/3D: Dedicated Audio Worker Thread"]
        RING -->|"Drains edge burst every 5ms"| SYNTH["Frequency & Duration Estimator (60..8000 Hz) + Soft Square-Wave PCM (44.1 kHz S16LE)"]
        SYNTH -->|"Linux: hal/Linux/audio_linux.c"| PA["libpulse-simple (PipeWire / PulseAudio)"]
        SYNTH -->|"FreeBSD: hal/BSD/audio_bsd.c"| OSS["Native FreeBSD OSS (/dev/dsp ioctl)"]
        SYNTH -->|"Windows: hal/Windows/audio_win32.c"| WINMM["Win32 WinMM (Beep / waveOut)"]
    end
```

- **Graceful Degradation:** If no audio daemon or `/dev/dsp` is present (e.g. headless CI or VM without sound), `x48_hal_audio_init()` silently enters no-op mode with zero errors.
- **Live Mute Toggle:** `x48_hal_audio_set_muted(bool)` flips an `atomic_bool` checked before enqueuing or playing.

---

## 2. Cross-Platform Storage & 100% Read-Only `~/.hp48/` Migration (`x48_runtime_hal.h`)

```mermaid
flowchart TD
    START["Startup: x48_resolve_state_dir()"] --> CLI{"--home <dir> passed on CLI?"}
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
| 1 | `x48_hal_audio_init` / `shutdown` | `pa_simple_new` (PipeWire/Pulse) | `open("/dev/dsp")` + OSS `ioctl` | `CreateThread` + `QueryPerformanceFrequency` |
| 2 | `x48_hal_audio_set_level` | Atomic ring push + `CLOCK_MONOTONIC` | Atomic ring push + `CLOCK_MONOTONIC` | Atomic ring push + `QueryPerformanceCounter` |
| 3 | `x48_hal_serial_init` | `/dev/ptmx` + `ptsname_r` | `posix_openpt` + `ptsname` | Clean no-op / Win32 Named Pipe |
| 4 | `x48_hal_monotonic_ns` | `clock_gettime(CLOCK_MONOTONIC)` | `clock_gettime(CLOCK_MONOTONIC)` | `QueryPerformanceCounter` |
| 5 | `x48_hal_wall_time` | `gettimeofday()` | `gettimeofday()` | `GetSystemTimeAsFileTime()` |
| 6 | `x48_hal_mkdir_p` | POSIX `mkdir(dir, 0755)` | POSIX `mkdir(dir, 0755)` | Win32 `_mkdir(dir)` (handles `/` and `\`) |
| 7 | `x48_hal_get_legacy_hp48_dir` | `$HOME/.hp48` | `$HOME/.hp48` | `%USERPROFILE%\.hp48` (or none) |
| 8 | `x48_hal_install_quit_signals` | `sigaction(SIGINT/SIGTERM)` + `SIGPIPE=IGN` | `sigaction(SIGINT/SIGTERM)` + `SIGPIPE=IGN` | `signal(SIGINT/SIGTERM)` |
| 9 | `x48_hal_sleep_ns` | `nanosleep()` | `nanosleep()` | `timeBeginPeriod(1)` + `Sleep()` |
| 10 | `x48_hal_download_file` | `fork`/`execvp` (`curl` / `wget`) | `fork`/`execvp` (`fetch` / `curl`) | Native in-process **`WinHTTP`** (`WINHTTP.DLL`, zero child processes) |
| 11 | `x48_hal_extract_zip` | `fork`/`execvp` (`unzip` / `tar`) | `fork`/`execvp` (`unzip` / `tar`) | Native in-process **`zlib`** (`inflateInit2`, zero child processes) |
| 12 | `x48_hal_acquire_single_instance` / `release_single_instance` | Kernel `flock(LOCK_EX \| LOCK_NB)` on `${XDG_RUNTIME_DIR:-/tmp}/xway48-<uid>.lock` (zero `/proc`) | Kernel `flock(LOCK_EX \| LOCK_NB)` on `${XDG_RUNTIME_DIR:-/tmp}/xway48-<uid>.lock` (zero `/proc`, zero `/sys`) | `CreateMutexW(L"Local\\XWay48_SingleInstance")` + `EnumWindows`/`ShowWindow`/`SetForegroundWindow` (`KERNEL32` + `USER32` only) |
| 13 | `x48_hal_open_uri` | Double-`fork` + `setsid()` + `execvp("xdg-open")` (fallback `gio open`, zero zombies) | Double-`fork` + `setsid()` + `execvp("xdg-open")` (fallback `gio open`, zero zombies) | `PathCreateFromUrlW()` + `ShellExecuteW(NULL, L"open", ...)` (`SHELL32` + `SHLWAPI` + `OLE32`, zero `gspawn-win64-helper.exe`) |
