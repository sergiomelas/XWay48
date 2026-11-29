# XWay48 Hardware & OS Abstraction Layer (`hal/`)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Canonical Architecture Specs:** [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) · [`SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) · [`HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) · [`HAL_AUDIO_AND_IO.md`](../Documentation/Architecture/HAL_AUDIO_AND_IO.md) · [`HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) · [`HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) · [`HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md)  
> **Multi-OS Build System:** [`builders/README.md`](../builders/README.md) · [`build/README.md`](../build/README.md)

---

## 1. Why `hal/` Is Cataloged This Way

XWay48 enforces a strict **Deep 3-Zone Dichotomic Architecture (`MOC-0.0.1-HAL-001`)** verified at every build by the pre-compile **6-Gate Dual-Zone HAL Purity Firewall** ([`builders/linux/BuildBin.sh`](../builders/linux/BuildBin.sh), [`builders/bsd/BuildBsd.sh`](../builders/bsd/BuildBsd.sh), and [`builders/windows/BuildWin.sh`](../builders/windows/BuildWin.sh)):

- **Zone 1 — Agnostic Saturn Core (`src/core/`, `src/*.c` → `libx48core.a`):** Pure ISO C11 HP 48SX / HP 48GX Saturn CPU, 20-bit bank-switched MMU, unified 500 Hz PI-DPLL synchronized clock, 8192 Hz T2 / 16 Hz T1 timers, `131×64` LCD VRAM decoder (`lcd_core.c`), 49-key hardware matrix & `KEYSTATE`/`KEYBUFFER` handshake (`core_input.c`), and `0.6.4`-compatible binary state persistence. Zero X11, GTK, Cairo, Pango, Wayland, PulseAudio, OSS, WinMM, `/dev/ptmx`, or OS-driver headers allowed.
- **Zone 2 — Frozen Pure ISO C11 Boundary Translators (`hal/Interfaces/`):** The **4 pure C11 header contracts** (plus umbrella `x48_frontend.h`) using strictly `<stdint.h>`, `<stdbool.h>`, and `<stddef.h>`. Zero OS, audio-daemon, PTY, or GUI toolkit types allowed.
- **Zone 3A — Shared Portable GUI Driver (`src/frontend/gtk3/`):** Modular **Vala + GTK3 + Cairo + PangoCairo** UI compiled identically across all **7 target platforms** (Linux/FreeBSD `KWin`, `Mutter`, `Labwc`; Windows `7 ⟷ 11+`) with zero `#ifdef _WIN32` / `#ifdef __FreeBSD__`.
- **Zone 3B / 3C / 3D — Mutually Exclusive Native OS Drivers (`hal/Linux/`, `hal/BSD/`, `hal/Windows/`):** Selected strictly at link time by the corresponding OS builder, with zero horizontal cross-talk.

### Why Separate `Linux/`, `BSD/`, and `Windows/` (Instead of Naive `POSIX`)?

1. **`hal/Linux/` (🐧 Linux Kernel & Userland — `build/linux/`):** Uses `libpulse-simple` (PipeWire/PulseAudio) for pure-mono 44.1 kHz lock-free SPSC audio, GNU Unix98 `/dev/ptmx` + `ptsname_r` serial PTYs, `flock` single-instance lock, `clock_gettime(CLOCK_MONOTONIC)` / `nanosleep`, `fork`/`execvp` (`curl`/`wget`, `unzip`/`tar`), and double-`fork` `xdg-open`/`gio open` URI launching (`builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh`).
2. **`hal/BSD/` (😈 Native FreeBSD 14.x / 15.x & GhostBSD — `build/bsd/`):** Uses base-system **OSS (`<sys/soundcard.h>` `/dev/dsp` ioctl)** for pure-mono 44.1 kHz SPSC audio, standard POSIX `posix_openpt(O_RDWR | O_NOCTTY)` + `ptsname`, `flock` single-instance lock, `fetch`/`curl` + `unzip`/`tar`, and double-`fork` `xdg-open`/`gio open` — with **zero `/proc`, zero `/sys`, zero `/bin/bash`, and zero PulseAudio dependency** (`builders/bsd/{BuildBsd,BuildPkg}.sh`).
3. **`hal/Windows/` (🪟 Native Windows `7 ⟷ 11+` Zero-DLL — `build/windows/`):** Uses persistent **WinMM `waveOut`** (`44.1 kHz` 1-ch mono lock-free SPSC ring), `QueryPerformanceCounter` + QPC-interpolated `GetSystemTimeAsFileTime` (~1 µs wall clock), `CreateMutexW` single-instance lock, in-process **`WinHTTP` + `zlib`** ROM download/ZIP extraction (zero child processes / zero AV triggers), `PathCreateFromUrlW` + **`ShellExecuteW`** native URI/folder opening (zero `gspawn-win64-helper.exe`), and Per-Monitor V2 HiDPI `xway48.manifest` + 7-res `xway48.rc` (`builders/windows/{BuildWin,BuildNsis}.sh`).

---

## 2. Directory Tree Overview

```text
hal/
├── README.md                 # This document
├── Interfaces/               # ZONE 2: Frozen Pure ISO C11 Boundary Translators (Firewall-Protected)
│   ├── x48_frontend.h        # Umbrella header including the 4 pure C11 contracts below
│   ├── x48_display_hal.h     # LCD 131x64 DTO, 6 annunciators, poll/wait, ROM wizard, 49-key matrix,
│   │                         # zero-timer KEYSTATE/KEYBUFFER & period/PLL-lock handshake seams
│   ├── x48_audio_hal.h       # Pure-mono beeper init/shutdown, OUT[2] bit 3 saturn_ns edge push,
│   │                         # end_note flush on SHUTDN, atomic mute toggle
│   ├── x48_serial_hal.h      # Wire/IR serial link lifecycle, baud rate, byte TX/RX polling
│   └── x48_runtime_hal.h     # Monotonic ns, sleep_ns, wall_time, mkdir_p, legacy ~/.hp48 probe,
│                             # single-instance lock, download_file, extract_zip, open_uri, signals
│
├── Linux/                    # ZONE 3B (Linux Only — builders/linux/ -> build/linux/)
│   ├── audio_linux.c         # libpulse-simple 44.1 kHz 1-ch mono SPSC ring locked to saturn_ns
│   ├── serial_linux.c        # Unix98 PTY (/dev/ptmx, grantpt, unlockpt, ptsname_r, termios)
│   └── runtime_linux.c       # clock_gettime, nanosleep, flock lock, curl/wget + unzip, xdg-open
│
├── BSD/                      # ZONE 3C (FreeBSD 14.x/15.x & GhostBSD — builders/bsd/ -> build/bsd/)
│   ├── audio_bsd.c           # Native OSS (<sys/soundcard.h> /dev/dsp ioctl) 44.1 kHz 1-ch mono SPSC ring
│   ├── serial_bsd.c          # POSIX posix_openpt(O_RDWR|O_NOCTTY) + grantpt + unlockpt + ptsname
│   └── runtime_bsd.c         # clock_gettime, nanosleep, flock lock, fetch/curl + unzip, xdg-open (0 /proc /sys)
│
└── Windows/                  # ZONE 3D (Windows 7 <-> 11+ Zero-DLL — builders/windows/ -> build/windows/)
    ├── audio_win32.c         # Persistent WinMM waveOut 44.1 kHz 1-ch mono SPSC ring locked to saturn_ns
    ├── serial_win32.c        # Non-blocking Win32 serial stub (future Named Pipe / COM bridge)
    ├── runtime_win32.c       # QPC monotonic + QPC-interpolated wall_time, CreateMutexW, in-process
    │                         # WinHTTP + zlib, PathCreateFromUrlW + ShellExecuteW, g_libintl_* bridge
    ├── xway48.manifest       # Per-Monitor V2 HiDPI + UTF-8 + Win 7..11 compatibility manifest
    └── xway48.rc             # 7-resolution xway48.ico (101 ICON) + VS_VERSION_INFO PE resource script
```
