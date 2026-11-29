# 🐧 XWAY48 LINUX BACKEND, BUILD & PACKAGING SPECIFICATION (`HAL_LINUX_BACKEND`)

> **Canonical Specification for Zone 3B Linux Native Drivers (`hal/Linux/`), Meson/Ninja Pipeline, 6-Gate HAL Purity Firewall & `.deb`/`.rpm` Packaging**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-LIN-005` • **Revision `2.2`** (`2026-11-29` • `v0.1.0` Public Beta 1 & `MOC-0.0.4-TIME-001` — Pure-Mono 44.1 kHz SPSC Audio Locked to `saturn_ns` + `end_note`, `flock` Single-Instance Lock & Double-`fork` `x48_hal_open_uri()`)  
> **Target Platforms:** Debian / Ubuntu / Mint / Pop!_OS (`.deb`), Fedora / openSUSE / RHEL (`.rpm`), Arch Linux — across **KWin**, **Mutter**, and **Labwc**  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_AUDIO_AND_IO.md](HAL_AUDIO_AND_IO.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)

---

## 📌 Table of Contents

1. [Zone 3B Linux Topology (Mermaid Architecture)](#1-zone-3b-linux-topology-mermaid-architecture)
2. [Zone 3B Module-by-Module Technical Specification (`hal/Linux/`)](#2-zone-3b-module-by-module-technical-specification-hallinux)
3. [Linux Build & Sequential Packaging Pipeline (`builders/linux/`)](#3-linux-build--sequential-packaging-pipeline-builderslinux)
4. [Runtime & Build Dependencies (Zero X11 Dev Packages)](#4-runtime--build-dependencies-zero-x11-dev-packages)

---

## 1. Zone 3B Linux Topology (Mermaid Architecture)

```mermaid
flowchart TD
    subgraph ZONE12 ["⚙️ Zone 1 Core (libx48core.a) + 🔀 Zone 2 Translators (hal/Interfaces/)"]
        CORE["Saturn Core + x48_{display,audio,serial,runtime}_hal.h"]
    end

    subgraph ZONE3A ["🎨 Zone 3A Shared Portable UI (src/frontend/gtk3/)"]
        GTK["GTK3 + Cairo + PangoCairo (Native Wayland xdg-shell)"]
    end

    subgraph ZONE3B ["🐧 Zone 3B Linux Kernel & Userland Drivers (hal/Linux/)"]
        AUD["audio_linux.c: libpulse-simple (PipeWire-Pulse / PulseAudio) + 4096-edge Atomic Ring"]
        SER["serial_linux.c: Unix98 PTY (/dev/ptmx, grantpt, unlockpt, ptsname_r) + termios"]
        RT["runtime_linux.c: clock_gettime(CLOCK_MONOTONIC) • gettimeofday • mkdir_p • sigaction • $HOME/.hp48"]
    end

    subgraph BUILD ["📦 Linux Packaging Pipeline (builders/linux/ -> build/linux/)"]
        FW["6-Gate Dual-Zone HAL Purity Firewall + readelf -d (0 libX11)"]
        MESON["Meson + Ninja (builddir/ release -O2/-O3, 0 warnings)"]
        DEB["BuildDeb.sh -> build/linux/xway48_{ver}_amd64.deb"]
        RPM["BuildRpm.sh -> build/linux/xway48-{ver}-1.x86_64.rpm"]
        FW --> MESON --> DEB
        MESON --> RPM
    end

    CORE <==>|"Pure C11 Contracts"| GTK
    CORE <==>|"Audio / Serial / Runtime Seams"| ZONE3B
    GTK -.->|"Audio Init & Mute"| AUD
    ZONE3B --> BUILD
```

---

## 2. Zone 3B Module-by-Module Technical Specification (`hal/Linux/`)

| File | Zone 2 Contract Implemented | Linux APIs Used | Horizontal Isolation Law |
| :--- | :--- | :--- | :--- |
| **`hal/Linux/audio_linux.c`** | `x48_audio_hal.h` | `libpulse-simple` (`pa_simple_new`, `pa_simple_write`, `pa_simple_drain` on `end_note`, 44.1 kHz 1-ch mono S16LE locked to `saturn_ns`), `pthread`, `clock_gettime(CLOCK_MONOTONIC)` | Zero GTK/X11/FreeBSD/Win32 headers. |
| **`hal/Linux/serial_linux.c`** | `x48_serial_hal.h` | `_GNU_SOURCE`, `/dev/ptmx`, `grantpt`, `unlockpt`, `ptsname_r`, `<termios.h>`, `select` | Zero GTK/X11/FreeBSD/Win32 headers. |
| **`hal/Linux/runtime_linux.c`** | `x48_runtime_hal.h` | `clock_gettime`, `nanosleep`, `gettimeofday`, POSIX `mkdir(0755)`, `flock(LOCK_EX\|LOCK_NB)` single-instance lock, `sigaction(SIGINT/SIGTERM)`, `SIGPIPE=IGN`, `fork`/`execvp` (`curl`/`wget`, `unzip`/`tar`), double-`fork` `xdg-open`/`gio open` (`x48_hal_open_uri`), `getenv("HOME")` | Zero GTK/X11/FreeBSD/Win32 headers. |

---

## 3. Linux Build & Sequential Packaging Pipeline (`builders/linux/`)

All builders are invoked from the repository root and run sequentially (never concurrently):

```bash
XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh
XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh
```

| Script | Deliverables | Enforced Gates |
| :--- | :--- | :--- |
| [`builders/linux/BuildBin.sh`](../../builders/linux/BuildBin.sh) | `build/linux/{xway48,dump2rom,mkcard,checkrom}` | Gates 1–5 (Zero X11, Zero Zone 1/2 leaks, Zero `libX11`/`libXext` via `readelf -d`, `0` warnings). |
| [`builders/linux/BuildDeb.sh`](../../builders/linux/BuildDeb.sh) | `build/linux/xway48_<ver>_amd64.deb` | Calls `BuildBin.sh`, installs binaries + `xway48.desktop` + `xway48.svg` + `USER_GUIDE.md` + `postinst` desktop/icon cache triggers. |
| [`builders/linux/BuildRpm.sh`](../../builders/linux/BuildRpm.sh) | `build/linux/xway48-<ver>-1.x86_64.rpm` | Calls `BuildBin.sh`, builds clean Fedora/openSUSE RPM via `rpmbuild`. |

---

## 4. Runtime & Build Dependencies (Zero X11 Dev Packages)

- **Runtime:** `libgtk-3-0t64 | libgtk-3-0`, `libcairo2`, `libpango-1.0-0`, `libpangocairo-1.0-0`, `libpulse0`.
- **Build-Time:** `meson`, `ninja-build`, `valac`, `gcc` (or `clang`), `pkg-config`, `libgtk-3-dev`, `libcairo2-dev`, `libpango1.0-dev`, `libpulse-dev`, `dpkg-dev`, `rpm`.
- **Packaged CLI Namespacing:** Standalone utilities install as `xway48-checkrom`, `xway48-dump2rom`, and `xway48-mkcard` to guarantee zero package file conflicts with classic `x48`.
- **Zero X11 Requirement:** `libx11-dev`, `libxext-dev`, and `libxt-dev` are **not** required to compile, link, or run XWay48.
