# 😈 XWAY48 FREEBSD BACKEND, BUILD & PACKAGING SPECIFICATION (`HAL_BSD_BACKEND`)

> **Canonical Specification for Zone 3C Native FreeBSD Kernel Drivers (`hal/BSD/`), Native VM Build Workflow & `pkg(8)` Packaging**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-BSD-006` • **Revision `2.2`** (`2026-11-29` • `v0.1.0` Public Beta 1 & `MOC-0.0.4-TIME-001` — Pure-Mono 44.1 kHz OSS SPSC Audio Locked to `saturn_ns`, Negotiated Rate/Ch Check, `flock` Single-Instance Lock & `x48_hal_open_uri()`)  
> **Target OS:** Stock **FreeBSD `14.x` / `15.x-RELEASE`** & **GhostBSD** (`amd64` / `aarch64`) across **KWin**, **Mutter**, and **Labwc**  
> **Target Assets:** `build/bsd/xway48` (+ CLI tools) & `build/bsd/xway48-<ver>.pkg` via POSIX `/bin/sh` `builders/bsd/{BuildBsd,BuildPkg}.sh`  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)

---

## 📌 Table of Contents

1. [Zone 3C FreeBSD 3-Zone Reuse Topology (Mermaid Architecture)](#1-zone-3c-freebsd-3-zone-reuse-topology-mermaid-architecture)
2. [Zero-Hack FreeBSD Kernel Invariants (No `/proc`, No `/sys`, No `/bin/bash`)](#2-zero-hack-freebsd-kernel-invariants-no-proc-no-sys-no-binbash)
3. [Zone 3C Module-by-Module Technical Specification (`hal/BSD/`)](#3-zone-3c-module-by-module-technical-specification-halbsd)
4. [Golden Host-to-VM Build & Artifact Retrieval Workflow](#4-golden-host-to-vm-build--artifact-retrieval-workflow)

---

## 1. Zone 3C FreeBSD 3-Zone Reuse Topology (Mermaid Architecture)

```mermaid
flowchart TD
    subgraph ZONE1 ["⚙️ Zone 1: 100% Reused Saturn Core (libx48core.a — 0 Edits)"]
        CORE["Saturn CPU • MMU • lcd_core.c • timer.c • init.c • romio.c • core_input.c • config_paths.c"]
    end

    subgraph ZONE2 ["🔀 Zone 2: Frozen Pure C11 Boundary Translators (hal/Interfaces/ — 0 Edits)"]
        TRANS["x48_display_hal.h • x48_audio_hal.h • x48_serial_hal.h • x48_runtime_hal.h"]
    end

    subgraph ZONE3A ["🎨 Zone 3A: 100% Reused GTK3 + Cairo + PangoCairo UI (src/frontend/gtk3/ — 0 Edits)"]
        GTK["Native Wayland GTK3 UI across FreeBSD GNOME/Mutter, KDE Plasma 6/KWin & Labwc"]
    end

    subgraph ZONE3C ["😈 Zone 3C: Native FreeBSD Kernel Drivers (hal/BSD/)"]
        AUD["audio_bsd.c: Native FreeBSD OSS (<sys/soundcard.h> /dev/dsp ioctl, 44.1 kHz S16LE)"]
        SER["serial_bsd.c: POSIX posix_openpt(O_RDWR|O_NOCTTY) + grantpt + unlockpt + ptsname"]
        RT["runtime_bsd.c: clock_gettime(CLOCK_MONOTONIC) • gettimeofday • mkdir_p • sigaction • $HOME/.hp48"]
    end

    CORE <==>|"Pure C11 Contracts"| TRANS
    TRANS <==>|"100% Shared UI"| GTK
    TRANS <==>|"FreeBSD Native Link"| ZONE3C
```

---

## 2. Zero-Hack FreeBSD Kernel Invariants (No `/proc`, No `/sys`, No `/bin/bash`)

1. **Zero `/proc` or `/sys` Assumptions:** Stock FreeBSD does not mount `procfs` or `sysfs`. All FreeBSD drivers use official base-system POSIX/FreeBSD headers only.
2. **Native FreeBSD OSS Audio:** Uses base-system `<sys/soundcard.h>` (`/dev/dsp`, `SNDCTL_DSP_SETFMT`, `SNDCTL_DSP_CHANNELS`, `SNDCTL_DSP_SPEED`) — zero PulseAudio or Linux ALSA dependencies required.
3. **POSIX `/bin/sh` & `/usr/local` Prefix:** Both `builders/bsd/BuildBsd.sh` and `builders/bsd/BuildPkg.sh` are strict POSIX `/bin/sh` scripts invoking base `cc` (Clang) and `pkgconf` (never assuming `/bin/bash`, GNU `make`, or `/usr/include` for ports).
4. **Zero Direct `libX11` / `libXext` Linkage:** Verified on `build/bsd/xway48` via `readelf -d`.

---

## 3. Zone 3C Module-by-Module Technical Specification (`hal/BSD/`)

| File | Zone 2 Contract Implemented | FreeBSD Base APIs Used |
| :--- | :--- | :--- |
| **`hal/BSD/audio_bsd.c`** | `x48_audio_hal.h` | `<sys/soundcard.h>`, `open("/dev/dsp", O_WRONLY)`, `ioctl` (`SNDCTL_DSP_SETFMT`, negotiated 1-ch mono `SNDCTL_DSP_CHANNELS` & 44.1 kHz `SNDCTL_DSP_SPEED`), lock-free SPSC ring locked to `saturn_ns` + `end_note`, `pthread`, `clock_gettime` |
| **`hal/BSD/serial_bsd.c`** | `x48_serial_hal.h` | `posix_openpt(O_RDWR \| O_NOCTTY)`, `grantpt`, `unlockpt`, `ptsname`, `<termios.h>` |
| **`hal/BSD/runtime_bsd.c`** | `x48_runtime_hal.h` | `clock_gettime`, `nanosleep`, `gettimeofday`, `mkdir(0755)`, `flock(LOCK_EX\|LOCK_NB)` single-instance lock, `sigaction(SIGINT/SIGTERM)`, `fork`/`execvp` (`fetch`/`curl`, `unzip`/`tar`), double-`fork` `xdg-open`/`gio open` (`x48_hal_open_uri`), `getenv("HOME")` |

---

## 4. Golden Host-to-VM Build & Artifact Retrieval Workflow

```mermaid
flowchart LR
    HOST["Linux Host Repo ({repo-root} — Single Source of Truth)"]
    VM["FreeBSD 15.1 VM (cc + pkgconf + pkg create)"]
    OUT["Linux Host build/bsd/ (xway48 + CLI tools + xway48-{ver}.pkg)"]

    HOST ==>|"1. rsync (exclude .git, build, builddir, deps)"| VM
    VM ==>|"2. ssh: ./builders/bsd/BuildPkg.sh (Firewall + Clang + pkg create)"| VM
    VM ==>|"3. scp build/bsd/*"| OUT
```

- **Never** edit source files directly inside the FreeBSD VM and **never** commit from the VM.
- Build dependencies on VM: base `cc`, `pkgconf`, `vala` (`valac`), `gtk3`, `cairo`, `pango`.
- Package installs natively on FreeBSD 15.x / GhostBSD under `/usr/local/` (with `xway48-{checkrom,dump2rom,mkcard}` CLI namespacing) via `sudo pkg add -f build/bsd/xway48-<ver>.pkg`.
