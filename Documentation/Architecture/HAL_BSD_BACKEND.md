# 😈 XWAY48 FREEBSD BACKEND BLUEPRINT (`HAL_BSD_BACKEND`)

> **Future Design-Before-Build Specification for Zone 3 FreeBSD Native Plug-In (`v0.6.0+`)**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-BSD-006` • **Revision `1.0`** (`2026-11-28` • Future Blueprint — Symmetry with WayPlank `v0.7.4`)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)

---

## 1. Plug-In Scope (Zero Zone 1 / Zone 2 Edits)

Because **Zone 1 (`src/core/`)** and **Zone 3 GTK3/Cairo Wayland Frontend (`src/frontend/gtk3/`)** are already 100% FreeBSD-compatible on FreeBSD 14.x/15.x & GhostBSD (GNOME/Mutter, KDE Plasma 6/KWin, Labwc), porting XWay48 to FreeBSD requires only a thin `hal/BSD/` kernel/audio driver layer:

| Subsystem | Linux (`hal/Linux/`) | FreeBSD (`hal/BSD/`) |
| :--- | :--- | :--- |
| **Windowing / UI** | `src/frontend/gtk3/` (Shared 100%) | `src/frontend/gtk3/` (Shared 100%) |
| **Beeper Audio** | `libpulse-simple` (PipeWire/PulseAudio) | Native FreeBSD OSS (`<sys/soundcard.h>` `/dev/dsp`) |
| **Serial Wire/IR PTY** | `/dev/ptmx` (`grantpt`/`unlockpt`/`ptsname_r`) | POSIX `posix_openpt(O_RDWR \| O_NOCTTY)` + `ptsname()` |
| **XDG Storage & Migration** | `~/.config/xway48`, `~/.local/share/xway48` | Identical XDG layout (Shared 100%) |
| **Packaging** | `builders/linux/{BuildDeb,BuildRpm}.sh` | `builders/bsd/{BuildBsd,BuildPkg}.sh` $\rightarrow$ `build/bsd/xway48-*.pkg` |
