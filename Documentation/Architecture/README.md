# 🏛️ XWAY48 MASTER SYSTEM ARCHITECTURE OVERVIEW

> **Canonical Top-Level Engineering Blueprint for the Unified Native Wayland & Multi-OS XWay48 HP 48 Saturn Emulator**  
> **Pedigree:** `x48` (Legacy X11/Xlib — Eddie C. Dost / G. Allen Morris III) ➔ **XWay48** (Native Wayland GTK3 + Cairo: KWin / Mutter / Labwc) ➔ Multi-OS Architecture (Linux / FreeBSD / Windows)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-MASTER-001` • **Revision `1.0`** (`2026-11-28` • **`MOC-0.1.0-ARCH-001`** Design-Before-Build Baseline Specification — Pre-M0 Freeze)  
> **Unified Brand & Executables:** **XWay48** (`build/linux/xway48` on Linux • `build/bsd/xway48` on FreeBSD • `build/windows/xway48.exe` on Windows)  
> **Active Milestone Baseline:** **`v0.1.0` (Design-Before-Build Documentation Freeze — Ready for M0 Core Isolation)**  
> **Quick Links:** [User Guide (`USER_GUIDE.md`)](../USER_GUIDE.md) • [Historic Archive (`Historic/`)](../Historic/README.md) • [X11-to-Wayland Audit](../Historic/x48_x11_to_wayland_report_en.md)

---

## 📌 Table of Contents

1. [ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate](#1-isa-88-management-of-change-moc-governance--design-before-build-gate)
   - [1.1 Zero-Hack Engineering Mandate (Official APIs & Typed Properties Only)](#11-zero-hack-engineering-mandate-official-apis--typed-properties-only)
2. [Executive Architectural Vision & The 3-Zone Dichotomic Boundary](#2-executive-architectural-vision--the-3-zone-dichotomic-boundary)
   - [2.1 Formal Definition of the Agnostic Boundary Translator Layer (`hal/Interfaces/`)](#21-formal-definition-of-the-agnostic-boundary-translator-layer-halinterfaces)
   - [2.2 Master 3-Zone Dichotomic Architecture Scheme](#22-master-3-zone-dichotomic-architecture-scheme)
3. [Navigation Map of the Architecture Specification Suite](#3-navigation-map-of-the-architecture-specification-suite)
4. [Target Repository Layout & Physical Isolation](#4-target-repository-layout--physical-isolation)
5. [WayPlank-Aligned Milestone Roadmap (`v0.1.0` ➔ `v0.6.0+`)](#5-wayplank-aligned-milestone-roadmap-v010--v060)
6. [Automated Dual-Zone HAL Purity Firewall](#6-automated-dual-zone-hal-purity-firewall)

---

## 1. ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate

Every structural change from upstream legacy `x48` (`X11/Xlib/XShm/Xrm/Autotools`) to native Wayland **XWay48** is governed under **ISA-88 Management of Change (`MOC-0.1.0-ARCH-001`)**:

| MOC Control Attribute | Normative Engineering Specification |
| :--- | :--- |
| **MOC Identifier & Revision** | **`MOC-0.1.0-ARCH-001` (`Rev 1.0` — 2026-11-28)** • Approval Authority: **Sergio Melas** (Maintainer) |
| **Change Rationale** | Establish a strict **dichotomic separation** between the **100% OS/Display-Agnostic HP 48 Saturn Emulator Core (`src/core/`)** and **Native Display, Input, Audio & OS Drivers (`hal/*`, `src/frontend/*`)** via an explicit **Agnostic Boundary Translator Layer (`hal/Interfaces/x48_frontend.h`)**, eradicating all X11/Xlib/XShm/Xrm/Autotools coupling from Day 1. |
| **Mandatory Execution Sequence** | **1. Design & Document (`Documentation/Architecture/*.md`)** $\rightarrow$ **2. Human MOC Validation** $\rightarrow$ **3. Zone 2 Frozen Translator (`hal/Interfaces/`)** $\rightarrow$ **4. Zone 1 Core Purification (`libx48core.a`, 0 X11 headers)** $\rightarrow$ **5. Zone 3 GTK3/Cairo Native Wayland Frontend** $\rightarrow$ **6. Automated Build & Purity Firewall (`0` warnings)** $\rightarrow$ **7. Live 3-Compositor ISA-88 FAT Sign-Off (`KWin`, `Mutter`, `Labwc`)**. |
| **Selected Frontend Toolkit** | **Option B: `GTK3` (`gtk+-3.0`) + `Cairo` (`cairo`)** running on the native Wayland GDK backend (`GDK_BACKEND=wayland`, zero XWayland fallback). |
| **Target Build System** | **Meson + Ninja** (C11, `-Wall -Wextra`, strict per-zone include path isolation) wrapped by non-interactive OS builders under `builders/{linux,bsd,windows}/`. |

### Document Revision History (`MOC-0.1.0-ARCH-001`)

| Revision | Date | Author | Summary of Architectural Changes |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-28` | Sergio Melas | **`MOC-0.1.0-ARCH-001`:** Initial ISA-88 Design-Before-Build architecture specification suite for XWay48 (`v0.1.0` baseline). Defined the 3-Zone architecture, Zone 2 `x48_frontend.h` contract, GTK3+Cairo Wayland frontend spec, Saturn Core isolation plan, audio/I/O boundary, and `v0.1.0`–`v0.6.0+` milestone roadmap. |

### 1.1 Zero-Hack Engineering Mandate (Official APIs & Typed Properties Only)

> [!CAUTION]
> **NO XWAYLAND FALLBACKS, NO SIGNAL-HANDLER HACKS, NO UNDOCUMENTED WORKAROUNDS:**  
> All code across Zone 1 (`src/core/`), Zone 2 (`hal/Interfaces/`), and Zone 3 (`src/frontend/`, `hal/*/`) MUST use official, documented C11, GTK3, Cairo, Wayland, and OS APIs:
> 1. **Native Wayland First:** Never force `GDK_BACKEND=x11` or rely on XWayland compatibility layers. All windowing, HiDPI scaling, keyboard input, clipboard, and drag-and-drop must run natively on Wayland across **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **Labwc (`wlroots`)**.
> 2. **No Async-Signal Event Loop Hacks:** Replace legacy `setitimer(ITIMER_REAL)` + `SIGALRM` + `pause()`/`sigsuspend()` polling with monotonic clock pacing (`clock_gettime(CLOCK_MONOTONIC)`) and clean GLib/GTK main-loop integration (`x48_fe_poll_events()` / `x48_fe_wait_event()`).
> 3. **HiDPI Scaling Mandatory:** Never assume `1x` integer device pixels; always render the HP 48 LCD and SX/GX faceplate through Cairo logical-to-device scaling (`gtk_widget_get_scale_factor()` + crisp integer/crisp-pixel LCD blitting).
> 4. **Non-Destructive Legacy Migration:** Migration from legacy `~/.hp48/` to XDG paths (`~/.config/xway48/`, `~/.local/share/xway48/`) MUST be **100% read-only** on `~/.hp48/`.

---

## 2. Executive Architectural Vision & The 3-Zone Dichotomic Boundary

XWay48 is engineered as a **single, clean, monolithic HP 48 SX/GX calculator emulator** partitioned into **three strictly isolated architectural zones**:

1. **Zone 1 — Northbound 100% OS/Display-Agnostic Saturn Core (`src/core/` ➔ `libx48core.a`):** Executes the HP 48 Saturn CPU, memory/MMU, T1/T2 hardware timers, ROM/RAM/Port1/Port2 persistence, RPL object inspection, disassembler, CLI debugger, and pure LCD VRAM decoding (`131×64` pixel matrix + 6 annunciator flags + contrast). **Zero X11, GTK, GDK, Cairo, Wayland, or Win32 headers or symbols exist in Zone 1.**
2. **Zone 2 — The Agnostic Boundary Translator Layer (`hal/Interfaces/`):** Pure C11 header contracts (`x48_frontend.h`) defining canonical data structures (`x48_lcd_state_t`, `x48_button_id_t`, `x48_config_t`) and bidirectional Core $\leftrightarrow$ Frontend callbacks.
3. **Zone 3 — Southbound Native Frontend & OS Drivers (`src/frontend/gtk3/` + `hal/{Linux,BSD,Windows}/`):** Implements the GTK3 + Cairo native Wayland window, SX/GX vector/bitmap faceplate rendering, 49-button hit-testing, keyboard/xkb mapping, clipboard/DnD, HP 48 beeper audio, and OS-specific serial/path plumbing.

### 2.1 Formal Definition of the Agnostic Boundary Translator Layer (`hal/Interfaces/`)

> [!IMPORTANT]
> **THE HAL PRIME DIRECTIVE:**  
> `HAL = Any part of the repository that depends on, communicates with, or negotiates with the display server, GUI toolkit, audio daemon, OS kernel, or host filesystem layout.`
> - **Zero Display/Toolkit Types Above or Inside `hal/Interfaces/`:** No `Display`, `Window`, `Pixmap`, `XImage`, `XEvent`, `GtkWidget`, `GdkEventKey`, `cairo_t`, `wl_surface`, or `HWND` may appear in `src/core/` or `hal/Interfaces/`.
> - **Compile-Time Enforcement:** `libx48core.a` is compiled by Meson with **zero** dependency on `gtk+-3.0`, `cairo`, `wayland-client`, or `x11`. Any accidental toolkit leak fails compilation immediately.

### 2.2 Master 3-Zone Dichotomic Architecture Scheme

```mermaid
flowchart TD
    subgraph ZONE1 ["⚙️ ZONE 1: 100% Display-Agnostic Saturn Core (src/core/ -> libx48core.a)"]
        direction LR
        CPU["Saturn CPU & MMU: emulate.c • memory.c • register.c • actions.c • device.c"]
        LCD_CORE["Pure LCD Decoder: lcd_core.c (131x64 pixels + 6 annunciators + contrast)"]
        STATE["Timers, State & Tools: timer.c • init.c • romio.c • rpl.c • disasm.c • debugger.c • cli_options.c"]
    end

    subgraph ZONE2 ["🔀 ZONE 2: Agnostic Boundary Translator Layer (hal/Interfaces/)"]
        direction TB
        HAL_FE["x48_frontend.h: x48_lcd_state_t • x48_fe_present_lcd • x48_fe_poll_events • x48_fe_audio_set_level • x48_core_key_event"]
    end

    subgraph ZONE3 ["🎨 ZONE 3: Native Frontend & OS Drivers (src/frontend/ + hal/)"]
        direction LR
        GTK_FE["🐧😈 GTK3 + Cairo Native Wayland Frontend: Window • LCD Blit • SX/GX Faceplate • 49-Key Hit-Test • Keyboard • Clipboard/DnD • Dialogs"]
        LIN_IO["🐧 hal/Linux/: PulseAudio/ALSA Beeper • Unix98 PTY Serial • XDG Paths & Read-Only ~/.hp48 Migration"]
        BSD_IO["😈 hal/BSD/ (v0.6.0+): OSS Audio • BSD PTY • pkg"]
        WIN_IO["🪟 hal/Windows/ (v0.6.0+): Zero-DLL GTK3/Cairo • WinMM/WASAPI Audio • NSIS"]
    end

    LCD_CORE ==>|"x48_lcd_state_t"| HAL_FE
    CPU ==>|"Events, Beeper, Connections"| HAL_FE
    STATE ==>|"Config & Lifecycle"| HAL_FE
    HAL_FE ==>|"GTK3/Cairo Wayland"| GTK_FE
    HAL_FE ==>|"Linux Audio/Serial/XDG"| LIN_IO
    HAL_FE -.->|"Future FreeBSD"| BSD_IO
    HAL_FE -.->|"Future Windows"| WIN_IO
```

---

## 3. Navigation Map of the Architecture Specification Suite

| Specification Document | Doc ID | Architectural Scope | Physical Directories Owned |
| :--- | :---: | :--- | :--- |
| **[`README.md`](README.md)** *(This Document)* | `DOC-ARCH-MASTER-001` | ISA-88 MOC governance, Zero-Hack Mandate, 3-Zone architecture, repository layout, `v0.1.0`–`v0.6.0+` roadmap, and Purity Firewall. | Repo root, `meson.build`, `Documentation/`, `builders/` |
| **[`SATURN_CORE_ENGINE.md`](SATURN_CORE_ENGINE.md)** | `DOC-ARCH-CORE-002` | Zone 1 HP 48 Saturn CPU, MMU, T1/T2 timers, monotonic pacing, `lcd_core.c` VRAM decoder, RPL/debugger, and GCC 16 / C11 modernization. | `src/core/` |
| **[`HAL_FRONTEND_GTK3.md`](HAL_FRONTEND_GTK3.md)** | `DOC-ARCH-FE-003` | Zone 2 `x48_frontend.h` contract + Zone 3 GTK3 & Cairo native Wayland frontend (LCD, SX/GX faceplate, 49 buttons, HiDPI, KWin/Mutter/Labwc parity, keyboard, clipboard/DnD). | `hal/Interfaces/`, `src/frontend/gtk3/` |
| **[`HAL_AUDIO_AND_IO.md`](HAL_AUDIO_AND_IO.md)** | `DOC-ARCH-IO-004` | HP 48 beeper (`saturn.OUT[2] & 0x8`), PTY wire/IR serial I/O, XDG directories (`~/.config/xway48`, `~/.local/share/xway48`), and read-only `~/.hp48` migration. | `hal/Interfaces/`, `hal/Linux/` |
| **[`HAL_LINUX_BACKEND.md`](HAL_LINUX_BACKEND.md)** | `DOC-ARCH-LIN-005` | Linux Meson/Ninja build, `builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh`, Dual-Zone HAL Purity Firewall, and `.deb`/`.rpm` packaging. | `hal/Linux/`, `builders/linux/`, `build/linux/` |
| **[`HAL_BSD_BACKEND.md`](HAL_BSD_BACKEND.md)** | `DOC-ARCH-BSD-006` | Future Design-Before-Build blueprint for FreeBSD native plug-in (OSS audio, BSD PTY, `builders/bsd/BuildPkg.sh`). | `hal/BSD/`, `builders/bsd/`, `build/bsd/` |
| **[`HAL_WINDOWS_BACKEND.md`](HAL_WINDOWS_BACKEND.md)** | `DOC-ARCH-WIN-007` | Future Design-Before-Build blueprint for Zero-DLL Windows plug-in (static GTK3/Cairo, WinMM/WASAPI audio, `builders/windows/BuildNsis.sh`). | `hal/Windows/`, `builders/windows/`, `build/windows/` |

---

## 4. Target Repository Layout & Physical Isolation

```text
xway48/
├── meson.build                     # Modern C11 Meson build enforcing Zone 1 / Zone 2 / Zone 3 isolation
├── Documentation/
│   ├── Architecture/               # Living ISA-88 Design-Before-Build & As-Built specifications
│   ├── Historic/                   # Forensic audit of upstream x48 X11/Xlib codebase
│   └── USER_GUIDE.md               # End-user manual & keyboard reference
├── Changelogs/                     # Per-milestone detailed technical changelogs (v0.1.0+)
├── FAT/                            # ISA-88 multi-compositor test protocols & lifetime bug register
├── hal/
│   ├── Interfaces/                 # ZONE 2: Frozen pure C11 HAL headers (x48_frontend.h)
│   ├── Linux/                      # ZONE 3: Linux audio, PTY serial & XDG runtime helpers
│   ├── BSD/                        # ZONE 3 (Future v0.6.0+): FreeBSD native drivers
│   └── Windows/                    # ZONE 3 (Future v0.6.0+): Windows native drivers
├── src/
│   ├── core/                       # ZONE 1: 100% display-agnostic Saturn core (libx48core.a)
│   ├── frontend/
│   │   └── gtk3/                   # ZONE 3: Native Wayland GTK3 + Cairo UI & faceplate
│   └── bitmaps/                    # Original HP 48 SX/GX 1-bit XBM glyphs & annunciator assets
├── builders/
│   └── linux/                      # BuildBin.sh, BuildDeb.sh, BuildRpm.sh (non-interactive)
└── build/
    └── linux/                      # Compiled xway48 binary, .deb & .rpm deliverables
```

---

## 5. WayPlank-Aligned Milestone Roadmap (`v0.1.0` ➔ `v0.6.0+`)

| Version | Milestone | Concrete Engineering Deliverable | Exit Gate |
| :---: | :---: | :--- | :--- |
| **`v0.1.0`** | **M0** | Modern Meson build, GCC 16 / C11 fixes (`serial.c`, `romio.c`, `init.c`, `rpl.c`), pure `libx48core.a` (0 X11 headers), `lcd_core.c`, `getopt_long`, frozen `hal/Interfaces/x48_frontend.h`, M0 link stub. | `0` warnings, `ldd` confirms `0` `libX11`/`libXext`. |
| **`v0.2.0`** | **M1** | **First Live Native Wayland Startup:** GTK3 + Cairo window displaying the live 131×64 HP 48 LCD, 6 annunciators, contrast levels, PC keyboard → HP 48 matrix input, and clean state save on window close. | Live HP 48 ROM boots & accepts keyboard input on native Wayland. |
| **`v0.3.0`** | **M2** | **Full Interactive HP 48 SX & GX Faceplate:** All 49 clickable buttons, pressed-state visuals, shifted labels (orange/blue/green), bezel, aspect-ratio-preserving resize, and crisp HiDPI / fractional scaling (`1x`, `1.25x`, `1.5x`, `2x`). | Full mouse + keyboard calculator parity on SX & GX ROMs. |
| **`v0.4.0`** | **M3** | **Persistence, I/O & Audio:** XDG paths (`~/.config/xway48/`, `~/.local/share/xway48/`) with **100% read-only migration from `~/.hp48/`**, GTK3 file dialogs + DnD for ROM/binary objects, clipboard copy/paste, and HP 48 beeper audio. | Zero writes to `~/.hp48/`, working beeper & object load. |
| **`v0.5.0`** | **M4** | **Multi-Compositor ISA-88 FAT & Packaging:** `builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh`, Dual-Zone HAL Purity Firewall, `.desktop`/icon/manpage, and 100% live FAT qualification across **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **Labwc (`wlroots`)**. | `100.0%` 3-compositor FAT pass, `0 [ko]`. |
| **`v0.6.0+`** | **M5+** | **Multi-OS Plug-Ins:** Native **FreeBSD** (`hal/BSD/`) and **Zero-DLL Windows** (`hal/Windows/`) drivers plugged beneath frozen `hal/Interfaces/` with zero Core edits. | Identical Zone 1 Core across Linux, FreeBSD & Windows. |

---

## 6. Automated Dual-Zone HAL Purity Firewall

Before every build/package (`builders/linux/BuildBin.sh` & Meson build gates), automated static checks enforce strict zone hygiene:

1. **Gate 1 — Zero X11 in Repository Build:** Zero `<X11/...>` includes in `src/core/`, `hal/Interfaces/`, and `src/frontend/gtk3/`.
2. **Gate 2 — Zero Toolkit Leaks in Zone 1 (`src/core/`):** Zero `#include <gtk/...>`, `<gdk/...>`, `<cairo...>`, `<wayland-...>`, or `<windows.h>`.
3. **Gate 3 — Zero OS/Toolkit Types in Zone 2 (`hal/Interfaces/`):** Pure C11 standard types (`<stdint.h>`, `<stdbool.h>`, `<stddef.h>`) only.
4. **Gate 4 — Zero `libX11` / `libXext` Runtime Linkage:** `ldd build/linux/xway48` must show zero direct `libX11` or `libXext` linkage.
5. **Gate 5 — Zero Compiler Warnings:** Clean C11 build under GCC 16 with `-Wall -Wextra`.
