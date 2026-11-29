# 🏛️ XWAY48 MASTER SYSTEM ARCHITECTURE OVERVIEW

> **Canonical Top-Level Engineering Blueprint for the Unified 3-OS / 7-Platform XWay48 HP 48 Saturn Emulator**  
> **Pedigree:** Classic `x48` (Legacy X11/Xlib — Eddie C. Dost / G. Allen Morris III) ➔ **XWay48** (Native Wayland GTK3 + Cairo + PangoCairo: KWin / Mutter / Labwc) ➔ Unified Multi-OS Engine (**Linux** / **FreeBSD** / **Windows `7 ⟷ 11+`**)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-MASTER-001` • **Revision `2.4`** (`2026-11-29` • **`v0.1.0` Public Beta 1 Promotion & `v0.0.4` 7-Platform ISA-88 Closure (`175/175` Qualified, `40` Squashed Bugs, `0 [ko]`)**: Unified 500 Hz Synchronized Saturn Clock, Pure-Mono 3-OS SPSC Audio, Zero-Timer `KEYSTATE`/`KEYBUFFER` Clipboard Paste & `DemoLine[]` Showcase, `x48_hal_open_uri()`, `CONTRIBUTING.md` & `hal/README.md`)  
> **Unified Brand & Executables:** **XWay48** (`build/linux/xway48` on Linux • `build/bsd/xway48` on FreeBSD • `build/windows/xway48.exe` on Windows `7 ⟷ 11+`)  
> **Quick Links:** [Repository Root `README.md`](../../README.md) • [User Guide (`USER_GUIDE.md`)](../USER_GUIDE.md) • [Contributing (`CONTRIBUTING.md`)](../../CONTRIBUTING.md) • [HAL Layer (`hal/README.md`)](../../hal/README.md) • [Historic X11 Audit](../Historic/x48_x11_to_wayland_report_en.md) • [Builders Guide](../../builders/README.md) • [Prebuilt Deliverables](../../build/README.md) • [Lifetime Bug Register](../../FAT/XWAY48_LIFETIME_BUG_REGISTER.md)

---

## 📌 Table of Contents

1. [ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate](#1-isa-88-management-of-change-moc-governance--design-before-build-gate)
   - [1.1 Document Revision History (`MOC-0.0.1-HAL-001`)](#11-document-revision-history-moc-001-hal-001)
   - [1.2 Zero-Hack Engineering Mandate (Official APIs & Typed Contracts Only)](#12-zero-hack-engineering-mandate-official-apis--typed-contracts-only)
2. [Deep 3-Zone Dichotomic Topology & The Agnostic Boundary Translator Layer](#2-deep-3-zone-dichotomic-topology--the-agnostic-boundary-translator-layer)
   - [2.1 Formal Definition of the 4-Contract Boundary Translator (`hal/Interfaces/`)](#21-formal-definition-of-the-4-contract-boundary-translator-halinterfaces)
   - [2.2 Master 3-Zone Dichotomic Architecture Scheme](#22-master-3-zone-dichotomic-architecture-scheme)
   - [2.3 Horizontal & Vertical Isolation Laws (Zero Cross-Talk)](#23-horizontal--vertical-isolation-laws-zero-cross-talk)
3. [Navigation Map of the Architecture Specification Suite](#3-navigation-map-of-the-architecture-specification-suite)
4. [Overall Logical Project Structure & Physical Isolation (`Linux` / `FreeBSD` / `Windows`)](#4-overall-logical-project-structure--physical-isolation-linux--freebsd--windows)
   - [4.1 Why `Linux` + `BSD` + `Windows` (Instead of Naive `POSIX`)](#41-why-linux--bsd--windows-instead-of-naive-posix)
   - [4.2 Canonical Repository Directory Tree](#42-canonical-repository-directory-tree)
   - [4.3 Dichotomic Separation: Zone 1 Core vs. Zone 2 Translators vs. Zone 3 Drivers](#43-dichotomic-separation-zone-1-core-vs-zone-2-translators-vs-zone-3-drivers)
5. [Complete File-by-File Diffused-to-Translated Migration Map (`x48` ➔ `XWay48`)](#5-complete-file-by-file-diffused-to-translated-migration-map-x48--xway48)
6. [7-Platform Target Matrix, Incremental Execution Plan & Automated 6-Gate HAL Purity Firewall](#6-7-platform-target-matrix-incremental-execution-plan--automated-6-gate-hal-purity-firewall)

---

## 1. ISA-88 Management of Change (MOC) Governance & Design-Before-Build Gate

Every structural change in XWay48 is governed under **ISA-88 Management of Change (`MOC-0.0.1-HAL-001`)**, strictly following formal **Design-Before-Build** discipline:

| MOC Control Attribute | Normative Engineering Specification |
| :--- | :--- |
| **MOC Identifier & Revision** | **`MOC-0.0.1-HAL-001` (`Rev 2.0` — 2026-11-28)** • Approval Authority: **Sergio Melas** (Maintainer) |
| **Architectural Objective** | Establish a **100% OS- and Display-Agnostic Zone 1 Saturn Core (`src/core/`)** and a **100% OS-Agnostic Shared GTK3/Cairo/PangoCairo UI (`src/frontend/gtk3/`)**, completely decoupled from Linux, FreeBSD, and Windows OS kernel/audio/serial/filesystem drivers (`hal/{Linux,BSD,Windows}/`) via **4 frozen pure-C11 Zone 2 translator headers (`hal/Interfaces/`)**. |
| **Mandatory Execution Sequence** | **1. Design & Validate Architecture Docs (`Documentation/Architecture/*.md`)** → **2. Human MOC Sign-Off** → **3. Freeze Zone 2 Translators (`hal/Interfaces/`)** → **4. Purify Zone 1 Core (`libx48core.a`, 0 OS `#ifdef`s)** → **5. Plug Zone 3B (`hal/Linux/`), 3C (`hal/BSD/`), 3D (`hal/Windows/`) Drivers** → **6. Pass 6-Gate HAL Purity Firewall (`0` warnings)** → **7. Live Multi-Platform ISA-88 FAT Sign-Off**. |
| **Rule of Iron (*Translator Before Driver*)** | **NEVER** sprinkle `#ifdef _WIN32`, `#ifdef __FreeBSD__`, `/dev/ptmx`, `<pwd.h>`, `<termios.h>`, `<sys/soundcard.h>`, `<pulse/*>`, or `<windows.h>` inside Zone 1 (`src/core/`) or Zone 3A (`src/frontend/gtk3/`). Every OS difference MUST cross a named Zone 2 C11 contract in `hal/Interfaces/`. |

### 1.1 Document Revision History (`MOC-0.0.1-HAL-001`)

| Revision | Date | Author | Summary of Architectural Changes |
| :---: | :---: | :--- | :--- |
| **`1.0`** | `2026-11-28` | Sergio Melas | Initial `MOC-0.1.0-ARCH-001` Design-Before-Build baseline for Linux Wayland M0–M2 bring-up (`x48_frontend.h`, GTK3 + Cairo + PangoCairo). |
| **`2.0`** | `2026-11-28` | Sergio Melas | **`MOC-0.0.1-HAL-001` Deep 3-Zone Multi-OS Topology:** Partitioned Zone 2 into **4 pure C11 boundary translator headers** (`x48_display_hal.h`, `x48_audio_hal.h`, `x48_serial_hal.h`, `x48_runtime_hal.h` + umbrella `x48_frontend.h`), formally split Zone 3 into **Zone 3A (Shared Portable GTK3/Cairo/PangoCairo UI)** + **Zone 3B (`hal/Linux/`)** + **Zone 3C (`hal/BSD/`)** + **Zone 3D (`hal/Windows/`)**, added full Mermaid architecture/sequence/state diagrams across all 7 specs, and formalized the 6-Gate Dual-Zone HAL Purity Firewall. |
| **`2.1`** | `2026-11-28` | Sergio Melas | **M3 Completion Sync:** Modularized Zone 3A into Vala (`XWay48Frontend.vala`, `FaceplateView.vala`, `RomManager.vala`, `Settings.vala`, `AboutDialog.vala`, `vapi/x48_hal.vapi`) + thin C11 helper `x48_faceplate_data.{h,c}`, added `Gtk.Application` + `GLib.Menu` Global Menu, official Wayland `gdk_wayland_window_announce_csd/ssd()`, 200 Hz PI-DPLL (`x48_hal_sleep_ns`), exact 8192 Hz wall-clock T1/T2 timers, and `xway48-*` packaged CLI namespacing. |
| **`2.2`** | `2026-11-28` | Sergio Melas | **M4 Finalization (`MOC-0.0.4-ARCH-002`):** Added 3-OS Single-Instance kernel lock (`flock` / `CreateMutexW`), content-hashed per-ROM RAM state slots (`states/<sx\|gx>-<hash>/`), compact `File → Preferences…` (`PreferencesDialog.vala`) & streamlined `File \| Edit \| Help` menu, monolithic 8-language `GResource` i18n (`x48_i18n.{h,c}`, `po/`), offline-illustrated 31-chapter `UserGuide.vala` (embedding 58 headless LCD PNGs + `alpha_banner.jpg`), non-destructive `EasterEgg.vala`, and archived legacy `x48` Autotools/X11 files into `Documentation/Historic/x48_upstream/`. |
| **`2.3`** | `2026-11-29` | Sergio Melas | **Unified Synchronized Saturn Clock (`MOC-0.0.4-TIME-001`):** Replaced competing timers with a single PI-DPLL-synchronized Saturn clock (`500 Hz`, `T = 2 ms`), exact `8192 Hz` T2 / `16 Hz` T1 fractional accumulators, purified `timer.c` (`x48_hal_wall_time()` with Win7–11 QPC microsecond interpolation), synchronized pure-mono 3-OS audio (`x48_hal_audio_set_level(level, saturn_ns)` + `end_note`), and deterministic end-of-period / PI-DPLL-lock handshake flags (`x48_core_get_period_seq()`, `x48_core_is_pll_locked()`). |
| **`2.4`** | `2026-11-29` | Sergio Melas | **`v0.1.0` Public Beta 1 Promotion & `v0.0.4` 7-Platform Qualification Closure (`175/175`, `40` Squashed Bugs):** Added zero-timer `KEYSTATE`/`KEYBUFFER` handshake (`x48_core_is_kbd_ready()`, `x48_core_get_kbd_tail()`, `0x137` immediate wakeup) powering `Paste Numbers`, `Paste String / Command` (Unicode / Full ASCII / Kermit), and act-by-act `DemoLine[]` `EasterEgg.vala`; added Zone 2 `x48_hal_open_uri()` (`ShellExecuteW` on Win32, double-`fork` `xdg-open`/`gio open` on Unix); added `CONTRIBUTING.md`, `hal/README.md`, and complete ISA-88 FSM governance in `FAT/XWAY48_LIFETIME_BUG_REGISTER.md`. |

### 1.2 Zero-Hack Engineering Mandate (Official APIs & Typed Contracts Only)

> [!CAUTION]
> **NO XWAYLAND FALLBACKS, NO SIGNAL-HANDLER HACKS, NO OS `#ifdef` SPAGHETTI:**  
> 1. **Native Wayland on Linux & FreeBSD:** All 6 Unix platforms (**Linux & FreeBSD × KDE Plasma 6 / GNOME Shell / Labwc**) run natively via GTK3's Wayland backend (`GDK_BACKEND=wayland`) with zero `libX11` / `libXext` direct linkage.
> 2. **Zero-DLL Native Win32 on Windows (`7 ⟷ 11+`):** Cross-compiled 100% on Linux via `x86_64-w64-mingw32-gcc` against the 4-Tier static GTK3/Cairo/Pango sysroot; `objdump -p` MUST show evergreen stock Windows OS DLLs only.
> 3. **Monotonic Pacing (Zero `SIGALRM`):** Legacy `setitimer(ITIMER_REAL)` + `SIGALRM` + `pause()` is permanently banned; all pacing uses `x48_hal_monotonic_ns()` and cooperative `x48_fe_wait_event(timeout_ms)`.
> 4. **100% Read-Only Legacy `~/.hp48/` Migration:** First-run migration copies `rom`, `hp48`, `ram`, `port1`, `port2` into the canonical XWay48 data directory (`~/.local/share/xway48/` on Unix, `%LOCALAPPDATA%\xway48\` on Windows) without ever modifying, moving, or deleting `~/.hp48/`.

---

## 2. Deep 3-Zone Dichotomic Topology & The Agnostic Boundary Translator Layer

XWay48 is partitioned into **three vertically isolated zones**, with **Zone 3** further subdivided horizontally into **one shared portable GUI driver (Zone 3A)** and **three mutually exclusive OS kernel/audio/serial/runtime plug-ins (Zones 3B, 3C, 3D)**:

1. **Zone 1 — Northbound 100% OS- & Display-Agnostic Saturn Core (`src/core/` ➔ `libx48core.a`):**
   - Executes the HP 48SX / HP 48GX 4-bit Saturn CPU, 20-bit bank-switched MMU, T1 (16 Hz) / T2 (8192 Hz) hardware timers, ROM/RAM/Port1/Port2 persistence (`0.6.4`-compatible binary format), RPL stack decoder, Saturn disassembler, CLI debugger, `131×64` LCD VRAM decoder (`lcd_core.c`), and 49-key hardware matrix (`core_input.c`).
   - **Zero** X11, GTK, GDK, Cairo, Pango, Wayland, PulseAudio, OSS, WinMM, `/dev/ptmx`, `<termios.h>`, `<pwd.h>`, or `<windows.h>` dependencies.
2. **Zone 2 — The Agnostic Boundary Translator Layer (`hal/Interfaces/`):**
   - **4 pure ISO C11 header contracts** (plus umbrella `x48_frontend.h`) using strictly `<stdint.h>`, `<stdbool.h>`, `<stddef.h>`.
   - Translates every northbound Core need (present LCD, poll/wait events, emit beeper edge, serial TX/RX, create directory, read monotonic clock) and every southbound UI intent (press key, save state, warm reset, copy Level 1 stack) into pure C POD structs and function seams.
3. **Zone 3 — Southbound Native Frontend & OS Plug-Ins:**
   - **Zone 3A (`src/frontend/gtk3/`):** Shared modular **Vala + GTK3 + Cairo + PangoCairo** UI compiled identically on Linux Wayland, FreeBSD Wayland, and Windows Win32 (`XWay48Frontend.vala`, `FaceplateView.vala`, `RomManager.vala`, `Settings.vala`, `AboutDialog.vala`, `vapi/x48_hal.vapi`, `x48_faceplate_data.{h,c}`, `faceplate_layout.h`).
   - **Zone 3B (`hal/Linux/`):** Linux-only `audio_linux.c` (PipeWire/PulseAudio `libpulse-simple`), `serial_linux.c` (Unix98 `/dev/ptmx`), `runtime_linux.c` (`clock_gettime`, `mkdir`, `sigaction`, XDG/HOME).
   - **Zone 3C (`hal/BSD/`):** FreeBSD-only `audio_bsd.c` (native OSS `<sys/soundcard.h>` `/dev/dsp`), `serial_bsd.c` (`posix_openpt`), `runtime_bsd.c` (`clock_gettime`, `mkdir`, `sigaction`, XDG/HOME; zero `/proc`/`/sys`).
   - **Zone 3D (`hal/Windows/`):** Windows-only `audio_win32.c` (WinMM `Beep`/`waveOut`), `serial_win32.c` (Named Pipe / stub), `runtime_win32.c` (`QueryPerformanceCounter`, `_mkdir`, `signal`, `%LOCALAPPDATA%`).

### 2.1 Formal Definition of the 4-Contract Boundary Translator (`hal/Interfaces/`)

| Zone 2 Header | Domain Owned | Direction | Implemented By |
| :--- | :--- | :---: | :--- |
| **`x48_display_hal.h`** | LCD `131×64` snapshot (`x48_lcd_state_t`), 6 annunciators, contrast, event loop (`poll`/`wait`), ROM wizard/load, 49-key matrix, Save/Reset/Throttle/Stack-Top/Version | Bidirectional (`Zone 1` ↔ `Zone 3A`) | `src/frontend/gtk3/*.vala` + `x48_faceplate_data.c` + `src/core/core_input.c` |
| **`x48_audio_hal.h`** | HP 48 beeper lifecycle (`init`/`shutdown`), `OUT[2]` bit 3 edge push, mute state | `Zone 1` & `Zone 3A` → `Zone 3B/3C/3D` | `hal/{Linux,BSD,Windows}/audio_*.c` |
| **`x48_serial_hal.h`** | Wire/IR serial link lifecycle, baud rate, byte TX/RX polling, endpoint status callback | `Zone 1` → `Zone 3B/3C/3D` | `hal/{Linux,BSD,Windows}/serial_*.c` |
| **`x48_runtime_hal.h`** | Monotonic clock (`ns`), wall clock (`sec`/`usec`), recursive `mkdir_p`, legacy `~/.hp48` path probe, signal/quit hooks | `Zone 1` → `Zone 3B/3C/3D` | `hal/{Linux,BSD,Windows}/runtime_*.c` |

### 2.2 Master 3-Zone Dichotomic Architecture Scheme

```mermaid
flowchart TD
    subgraph ZONE1 ["⚙️ ZONE 1: 100% OS- & Display-Agnostic Saturn Core (src/core/ -> libx48core.a)"]
        direction LR
        CPU["Saturn CPU & MMU: emulate.c • register.c • memory.c • actions.c • device.c"]
        LCD["Pure LCD Decoder: lcd_core.c (131x64 pixels + 6 annunciators + contrast)"]
        STATE["Timers, Persistence & Tools: timer.c • init.c • romio.c • config_paths.c • core_input.c • cli_options.c • rpl.c • disasm.c • debugger.c"]
    end

    subgraph ZONE2 ["🔀 ZONE 2: Frozen Pure C11 Boundary Translator Layer (hal/Interfaces/)"]
        direction LR
        T_DISP["x48_display_hal.h (LCD DTO • Events • Keys • ROM Picker • Stack Top)"]
        T_AUD["x48_audio_hal.h (Beeper Init/Shutdown • Edge Level • Mute)"]
        T_SER["x48_serial_hal.h (Wire/IR Init • Baud • TX/RX)"]
        T_RT["x48_runtime_hal.h (Monotonic ns • Wall Time • mkdir_p • Paths • Signals)"]
    end

    subgraph ZONE3A ["🎨 ZONE 3A: Shared Portable GUI Driver (src/frontend/gtk3/ — 100% Reused Across All 7 Platforms)"]
        GTK_UI["Modular Vala GTK3 UI (XWay48Frontend • FaceplateView • RomManager • Settings • AboutDialog + x48_faceplate_data.{h,c} + faceplate_layout.h)"]
    end

    subgraph ZONE3_OS ["🔌 ZONE 3B / 3C / 3D: Mutually Exclusive Native OS Kernel Drivers (Link-Time Selected)"]
        direction LR
        LIN["🐧 ZONE 3B hal/Linux/: audio_linux.c (PulseAudio/PipeWire) • serial_linux.c (Unix98 /dev/ptmx) • runtime_linux.c"]
        BSD["😈 ZONE 3C hal/BSD/: audio_bsd.c (Native OSS /dev/dsp) • serial_bsd.c (posix_openpt) • runtime_bsd.c"]
        WIN["🪟 ZONE 3D hal/Windows/: audio_win32.c (WinMM) • serial_win32.c (Win32 Stub/Pipe) • runtime_win32.c (QPC/_mkdir)"]
    end

    LCD ==>|"x48_lcd_state_t"| T_DISP
    CPU ==>|"Poll/Wait & Keys"| T_DISP
    CPU ==>|"OUT bit 3 Edges"| T_AUD
    CPU ==>|"UART TX/RX"| T_SER
    STATE ==>|"Clocks, mkdir_p, Paths"| T_RT

    T_DISP <==>|"100% Shared UI"| GTK_UI
    GTK_UI -.->|"Audio Init/Mute"| T_AUD

    T_AUD ==>|"Linux Build"| LIN
    T_SER ==>|"Linux Build"| LIN
    T_RT  ==>|"Linux Build"| LIN

    T_AUD ==>|"FreeBSD Build"| BSD
    T_SER ==>|"FreeBSD Build"| BSD
    T_RT  ==>|"FreeBSD Build"| BSD

    T_AUD ==>|"Windows Cross-Build"| WIN
    T_SER ==>|"Windows Cross-Build"| WIN
    T_RT  ==>|"Windows Cross-Build"| WIN
```

### 2.3 Horizontal & Vertical Isolation Laws (Zero Cross-Talk)

```mermaid
flowchart LR
    Z1["Zone 1: src/core/ (ISO C11 Only)"]
    Z2["Zone 2: hal/Interfaces/ (Pure C11 Headers)"]
    Z3A["Zone 3A: src/frontend/gtk3/ (GTK3+Cairo+Pango)"]
    Z3B["Zone 3B: hal/Linux/"]
    Z3C["Zone 3C: hal/BSD/"]
    Z3D["Zone 3D: hal/Windows/"]

    Z1 -->|"ALLOWED: includes Zone 2 only"| Z2
    Z3A -->|"ALLOWED: includes Zone 2 only"| Z2
    Z3B -->|"ALLOWED: implements Zone 2"| Z2
    Z3C -->|"ALLOWED: implements Zone 2"| Z2
    Z3D -->|"ALLOWED: implements Zone 2"| Z2

    Z3A x--x|"FORBIDDEN: No Linux/BSD/Win32 headers"| Z3B
    Z3A x--x|"FORBIDDEN: No Linux/BSD/Win32 headers"| Z3C
    Z3A x--x|"FORBIDDEN: No Linux/BSD/Win32 headers"| Z3D
    Z1  x--x|"FORBIDDEN: No GTK/Cairo/X11/OS drivers"| Z3A
```

1. **Vertical Isolation:** `src/core/` compiles into `libx48core.a` with **zero** GUI or OS-driver include paths.
2. **Horizontal Isolation:** `src/frontend/gtk3/` NEVER includes headers from `hal/Linux/`, `hal/BSD/`, or `hal/Windows/`, and NEVER calls OS-named functions (`x48_audio_linux_*`). It calls only `x48_hal_*` symbols from `hal/Interfaces/`.
3. **Link-Time Plug-In:** The builder (`builders/linux/`, `builders/bsd/`, or `builders/windows/`) selects **exactly one** OS driver directory (`hal/Linux/`, `hal/BSD/`, or `hal/Windows/`) at link time.

---

## 3. Navigation Map of the Architecture Specification Suite

| Specification Document | Doc ID | Rev | Architectural Scope | Physical Directories Owned |
| :--- | :---: | :---: | :--- | :--- |
| **[`README.md`](README.md)** *(This Document)* | `DOC-ARCH-MASTER-001` | `2.4` | ISA-88 MOC governance, 3-Zone Dichotomic Topology, 4-Contract Translator Map, Isolation Laws, 7-Platform Roadmap & 6-Gate Firewall. | Repo root, `VERSION`, `CONTRIBUTING.md`, `meson.build`, `Documentation/`, `builders/` |
| **[`SATURN_CORE_ENGINE.md`](SATURN_CORE_ENGINE.md)** | `DOC-ARCH-CORE-002` | `2.3` | Zone 1 Saturn CPU/MMU, `SHUTDN` state machine, Unified 500 Hz PI-DPLL Saturn clock & deterministic `KEYSTATE`/`KEYBUFFER` + period/lock flags, pure `131×64` LCD decoder, synchronized 8192 Hz T2 / 16 Hz T1, `0.6.4` state compatibility & Win32 `"rb"`/`"wb"` I/O. | `src/core/`, `src/*.c` (Core files) |
| **[`HAL_FRONTEND_GTK3.md`](HAL_FRONTEND_GTK3.md)** | `DOC-ARCH-FE-003` | `2.6` | Zone 2 `x48_display_hal.h` + Zone 3A Modular Vala GTK3/Cairo/PangoCairo UI: 49-button 3D SX/GX faceplate, inverse hit-testing, `MIN_SIZE \| ASPECT`, Global Menu, ROM Wizard, zero-timer Clipboard Paste & `DemoLine[]` Showcase, 9-lang `GResource` i18n, offline User Guide. | `hal/Interfaces/x48_display_hal.h`, `src/frontend/gtk3/` |
| **[`HAL_AUDIO_AND_IO.md`](HAL_AUDIO_AND_IO.md)** | `DOC-ARCH-IO-004` | `2.5` | Zone 2 `x48_audio_hal.h`, `x48_serial_hal.h`, `x48_runtime_hal.h`: pure-mono `saturn_ns` SPSC beeper ring + `end_note`, read-only `~/.hp48` migration, single-instance lock, `open_uri`, `sleep_ns`/`download_file`/`extract_zip` 3-OS equivalence matrix. | `hal/Interfaces/x48_{audio,serial,runtime}_hal.h`, `src/core/config_paths.c` |
| **[`HAL_LINUX_BACKEND.md`](HAL_LINUX_BACKEND.md)** | `DOC-ARCH-LIN-005` | `2.2` | Zone 3B Linux drivers (`hal/Linux/`), pure-mono PipeWire/PulseAudio SPSC audio, `flock` lock, `xdg-open`, Meson/Ninja + `valac` build, `builders/linux/{BuildBin,BuildDeb,BuildRpm}.sh` → `build/linux/`, `xway48-*` CLI namespacing & 6-Gate Firewall. | `hal/Linux/`, `builders/linux/`, `build/linux/` |
| **[`HAL_BSD_BACKEND.md`](HAL_BSD_BACKEND.md)** | `DOC-ARCH-BSD-006` | `2.2` | Zone 3C FreeBSD 14.x/15.x/GhostBSD native drivers (`hal/BSD/`), pure-mono OSS audio, `posix_openpt`, `flock` lock, `fetch`/`unzip`, `xdg-open`, POSIX `/bin/sh` + `valac` `builders/bsd/{BuildBsd,BuildPkg}.sh` → `build/bsd/`. | `hal/BSD/`, `builders/bsd/`, `build/bsd/` |
| **[`HAL_WINDOWS_BACKEND.md`](HAL_WINDOWS_BACKEND.md)** | `DOC-ARCH-WIN-007` | `2.2` | Zone 3D Windows `7 ⟷ 11+` Zero-DLL drivers (`hal/Windows/`), pure-mono persistent WinMM `waveOut` SPSC audio, `CreateMutexW`, QPC wall-time, `PathCreateFromUrlW`+`ShellExecuteW`, Per-Monitor V2 manifest, 7-res `.ico`, in-process `WinHTTP` + `zlib`, `objdump -p` Zero-DLL Gate & `zlib` NSIS packaging. | `hal/Windows/`, `builders/windows/`, `build/windows/` |

---

## 4. Overall Logical Project Structure & Physical Isolation (`Linux` / `FreeBSD` / `Windows`)

### 4.0 Overall Logical System & Repository Structure (Master Mermaid Scheme)

```mermaid
flowchart TD
    subgraph GOV ["📋 ISA-88 Governance, Metadata & Qualification"]
        direction LR
        VER["VERSION (Single Source of Truth)"]
        DOCS["Documentation/Architecture/ (7 MOC Specs) + USER_GUIDE.md"]
        FAT["FAT/ (7-Platform Test Protocols & Bug Register) + Changelogs/"]
    end

    subgraph USER ["👤 User Runtime & Non-Destructive Storage"]
        direction LR
        CLI["CLI Options (getopt_long) & Desktop Launcher (data/xway48.desktop + .svg)"]
        STORE["Canonical User Data: ~/.local/share/xway48 (Unix) • %LOCALAPPDATA%/xway48 (Win32)"]
        LEGACY["Legacy ~/.hp48/ (100% Read-Only First-Run Copy — Never Modified)"]
        LEGACY -.->|"Read-Only Migration"| STORE
    end

    subgraph Z1 ["⚙️ ZONE 1: 100% OS- & Display-Agnostic Saturn Core (src/core/ -> libx48core.a)"]
        direction LR
        Z1_CPU["Saturn CPU, MMU & Timers (emulate • register • memory • actions • device • timer)"]
        Z1_LCD["Pure LCD Decoder (lcd_core.c -> 131x64 + 6 Annunciators + Contrast)"]
        Z1_STATE["State, Input & Tools (init • romio • config_paths • core_input • cli_options • rpl • disasm • debugger)"]
    end

    subgraph Z2 ["🔀 ZONE 2: Frozen Pure C11 Boundary Translators (hal/Interfaces/)"]
        direction LR
        H_DISP["x48_display_hal.h"]
        H_AUD["x48_audio_hal.h"]
        H_SER["x48_serial_hal.h"]
        H_RT["x48_runtime_hal.h"]
    end

    subgraph Z3A ["🎨 ZONE 3A: Shared Portable GUI Frontend (src/frontend/gtk3/ — 100% Reused Across All 7 Platforms)"]
        GTK_APP["GTK3 + Cairo + PangoCairo: 49-Key SX/GX Faceplate • HiDPI & 1:2 Aspect Snap • Smart Hybrid Keymap • Menu • Clipboard • DnD • ROM Picker"]
    end

    subgraph Z3_OS ["🔌 ZONE 3B / 3C / 3D: Link-Time OS Drivers + 1:1 Builders -> Deliverables"]
        direction LR
        subgraph LIN_PIPE ["🐧 Linux (KWin • Mutter • Labwc)"]
            L_DRV["hal/Linux/: audio_linux • serial_linux • runtime_linux"]
            L_BLD["builders/linux/: BuildBin • BuildDeb • BuildRpm"]
            L_OUT["build/linux/: xway48 • .deb • .rpm"]
            L_DRV --> L_BLD --> L_OUT
        end
        subgraph BSD_PIPE ["😈 FreeBSD (KWin • Mutter • Labwc)"]
            B_DRV["hal/BSD/: audio_bsd (OSS) • serial_bsd • runtime_bsd"]
            B_BLD["builders/bsd/: BuildBsd • BuildPkg (POSIX sh)"]
            B_OUT["build/bsd/: xway48 • .pkg"]
            B_DRV --> B_BLD --> B_OUT
        end
        subgraph WIN_PIPE ["🪟 Windows (Win 7 <-> 11+ Zero-DLL)"]
            W_DRV["hal/Windows/: audio_win32 • serial_win32 • runtime_win32"]
            W_BLD["builders/windows/: BuildWin • BuildNsis (MinGW Static)"]
            W_OUT["build/windows/: xway48.exe • Setup.exe"]
            W_DRV --> W_BLD --> W_OUT
        end
    end

    GOV -.->|"Governs MOC & 6-Gate Firewall"| Z3_OS
    CLI --> Z1
    STORE <--> Z1_STATE
    Z1 <==>|"Pure C11 Structs & Seams"| Z2
    Z2 <==>|"Display & Input"| Z3A
    Z2 <==>|"Audio / Serial / Runtime"| L_DRV
    Z2 <==>|"Audio / Serial / Runtime"| B_DRV
    Z2 <==>|"Audio / Serial / Runtime"| W_DRV
```

### 4.1 Why `Linux` + `BSD` + `Windows` (Instead of Naive `POSIX`)

A naive `POSIX` vs. `Windows` split breaks down in systems engineering for two concrete reasons:
1. **Linux Audio & PTY APIs Are Not Universal POSIX:** `libpulse-simple` (PipeWire/PulseAudio) and GNU `ptsname_r()` (`_GNU_SOURCE`, `/dev/ptmx`) are Linux-specific; stock **FreeBSD** uses native base-system **OSS (`<sys/soundcard.h>` `/dev/dsp`)** and standard `posix_openpt()` + `ptsname()` with zero `/proc` or `/sys` assumptions.
2. **100% UI Sharing Across All 7 Platforms:** Placing the GTK3 + Cairo + PangoCairo faceplate in **Zone 3A (`src/frontend/gtk3/`)** lets **Linux Wayland**, **FreeBSD Wayland**, and **Windows Win32** share 100% of the UI code while swapping only `hal/Linux/` vs. `hal/BSD/` vs. `hal/Windows/` at link time.

### 4.2 Canonical Repository Directory Tree

```text
xway48/
├── VERSION                         # Single Source of Truth release metadata (Version, Decoration, Maintainer)
├── CONTRIBUTING.md                 # Contribution tracks, 3-Zone HAL & Zero-Timer rules, ISA-88 PR FAT policy
├── meson.build                     # Linux primary build (Zone 1 static archive + Zone 3 executable)
├── src/                            # ⚙️ ZONE 1 (Core) + 🎨 ZONE 3A (Shared Portable UI)
│   ├── main_xway48.c               # 100% OS-agnostic entry point (delegates signals/init to Zone 2)
│   ├── emulate.c, register.c       # Saturn 4-bit CPU ALU & opcode execution (OUT=C beeper seam)
│   ├── memory.c, actions.c         # 20-bit SX/GX MMU (NULL-guarded ports) & SHUTDN state machine
│   ├── device.c, timer.c           # MMIO dirty flags & T1 (16 Hz) / T2 (8192 Hz) hardware timers
│   ├── init.c, romio.c             # ROM unpacker & 0.6.4 binary state persistence
│   ├── rpl.c, disasm.c, debugger.c # RPL stack decoder, Saturn disassembler & CLI debugger
│   ├── errors.c, dump2rom.c, mkcard.c, checkrom.c # Standalone X11-free CLI utilities
│   ├── core/                       # Pure Zone 1 modules written/extracted for XWay48
│   │   ├── lcd_core.c              # Pure 131x64 LCD VRAM + 6-annunciator + contrast decoder
│   │   ├── core_input.c            # 49-key Saturn hardware matrix + Save/Reset/Stack-Top helpers
│   │   ├── cli_options.{c,h}       # Portable getopt_long CLI parser (replaces X11 XrmDatabase)
│   │   └── config_paths.c          # Cross-OS state dir resolver + 100% read-only ~/.hp48 migration
│   ├── frontend/
│   │   └── gtk3/                   # 🎨 ZONE 3A: 100% Shared Portable Modular Vala GUI (Linux/FreeBSD/Windows)
│   │       ├── XWay48Frontend.vala # Gtk.Application, Global Menu, frameless CSD/SSD, keymap, zero-timer Paste, DnD
│   │       ├── FaceplateView.vala  # Cairo + PangoCairo 49-key SX/GX faceplate, NEAREST LCD, inverse hit-test
│   │       ├── RomManager.vala     # <data_dir>/roms/ library, hpcalc.org wizard, local importer, Switch ROM
│   │       ├── PreferencesDialog.vala # Compact single-card Preferences dialog (speed, audio, frameless, save policy)
│   │       ├── Settings.vala       # settings.ini persistence (frameless, throttle, mute, window geometry, save policy)
│   │       ├── UserGuide.vala      # Offline-illustrated 31-chapter User Guide viewer (58 GResource PNGs + banner)
│   │       ├── EasterEgg.vala      # Non-destructive zero-timer DemoLine[] SX/GX RPL showcase
│   │       ├── AboutDialog.vala    # 3-tab About / Credits / GPLv3+ License dialog driven by VERSION
│   │       ├── vapi/x48_hal.vapi   # Vala bindings to Zone 2 x48_frontend.h & x48_faceplate_data.h
│   │       ├── x48_faceplate_data.{h,c} # Thin C11 ABI bridge, XBM annunciators, RGB24 blit, Wayland CSD/SSD
│   │       ├── x48_i18n.{h,c}      # Zero-hardcode in-RAM GResource .mo resolver (9 languages)
│   │       └── faceplate_layout.h  # Declarative 49-button HP 48SX & HP 48GX geometry & labels
│   └── bitmaps/                    # Original 1-bit XBM annunciator assets (ann_*.h)
├── hal/                            # 🏛️ Physically Isolated Boundary Translators & OS Drivers
│   ├── README.md                   # HAL zone catalog & directory overview
│   ├── Interfaces/                 # 🔀 ZONE 2: Frozen Pure C11 Boundary Translators (0 OS types!)
│   │   ├── x48_frontend.h          # Umbrella header including the 4 pure C11 contracts below
│   │   ├── x48_display_hal.h       # LCD DTO, 6 annunciators, poll/wait, ROM picker, key/KEYSTATE/menu seams
│   │   ├── x48_audio_hal.h         # Beeper init/shutdown, OUT bit 3 saturn_ns edge push, end_note, mute
│   │   ├── x48_serial_hal.h        # Wire/IR serial init, baud, TX, RX seams
│   │   └── x48_runtime_hal.h       # Monotonic ns, wall time, mkdir_p, flock/mutex, download/unzip, open_uri, signals
│   ├── Linux/                      # 🐧 ZONE 3B: Linux Kernel & Userland Drivers
│   │   ├── audio_linux.c           # libpulse-simple (PipeWire/PulseAudio) 44.1 kHz 1-ch mono SPSC ring
│   │   ├── serial_linux.c          # Unix98 PTY (/dev/ptmx, grantpt, unlockpt, ptsname_r)
│   │   └── runtime_linux.c         # clock_gettime, flock, mkdir_p, curl/wget+unzip, xdg-open, sigaction
│   ├── BSD/                        # 😈 ZONE 3C: Native FreeBSD 14.x/15.x & GhostBSD Drivers
│   │   ├── audio_bsd.c             # Native FreeBSD OSS (<sys/soundcard.h> /dev/dsp) 44.1 kHz 1-ch mono SPSC ring
│   │   ├── serial_bsd.c            # POSIX posix_openpt(O_RDWR|O_NOCTTY) + ptsname
│   │   └── runtime_bsd.c           # clock_gettime, flock, mkdir_p, fetch/curl+unzip, xdg-open (0 /proc /sys)
│   └── Windows/                    # 🪟 ZONE 3D: Native Windows (7 <-> 11+) Zero-DLL Drivers
│       ├── audio_win32.c           # Persistent WinMM waveOut 44.1 kHz 1-ch mono SPSC ring locked to saturn_ns
│       ├── serial_win32.c          # Clean Win32 serial stub / future Named Pipe bridge
│       ├── runtime_win32.c         # QPC monotonic & wall time, CreateMutexW, WinHTTP+zlib, ShellExecuteW
│       ├── xway48.manifest         # Per-Monitor V2 HiDPI + UTF-8 + Win 7..11 manifest
│       └── xway48.rc               # 7-resolution xway48.ico + VS_VERSION_INFO PE resources
├── data/                           # Desktop assets & GResource bundle (xway48.desktop, xway48.svg, alpha_banner.jpg, xway48.gresource.xml)
├── po/                             # Zero-hardcode Python i18n generator & 9-language catalog (en, ca, de, es, fr, it, ru, uk, zh_CN)
├── builders/                       # 1:1 Per-OS Non-Interactive Builders
│   ├── README.md                   # Builder matrix & quick commands
│   ├── linux/                      # BuildBin.sh, BuildDeb.sh, BuildRpm.sh
│   ├── bsd/                        # BuildBsd.sh, BuildPkg.sh (POSIX /bin/sh)
│   └── windows/                    # BuildWin.sh, BuildNsis.sh (MinGW static cross-build)
├── build/                          # Prebuilt Multi-OS Deliverables (scratch lives in builddir/)
│   ├── README.md                   # Deliverable index
│   ├── linux/                      # xway48, dump2rom, mkcard, checkrom, .deb, .rpm
│   ├── bsd/                        # xway48, dump2rom, mkcard, checkrom, .pkg
│   └── windows/                    # xway48.exe (Zero-DLL), XWay48-<ver>-Setup.exe
├── Changelogs/                     # Per-milestone technical changelogs (CHANGELOG_v*.md)
├── FAT/                            # ISA-88 3-Compositor/7-Platform FAT Protocols, Test Helpers & Lifetime Bug Register
└── Documentation/
    ├── USER_GUIDE.md               # 31-chapter illustrated end-user manual & verified command dictionary
    ├── User Guide Generated Pictures/ # 58 lossless headless LCD PNGs, provenance README.md & Scraper Code/
    ├── Architecture/               # Living ISA-88 Architecture Specification Suite (7 .md specs)
    └── Historic/                   # Upstream x48 X11-to-Wayland audit & archived legacy x48_upstream/ sources
```

### 4.3 Dichotomic Separation: Zone 1 Core vs. Zone 2 Translators vs. Zone 3 Drivers

| Stays in Zone 1 (`src/core/` & `src/*.c` — 100% OS-Agnostic) | Zone 2 Boundary Translator (`hal/Interfaces/`) | Zone 3A Shared UI (`src/frontend/gtk3/`) & Zone 3B/3C/3D Drivers (`hal/*/`) |
| :--- | :--- | :--- |
| `emulate.c`, `register.c`, `memory.c`, `actions.c`, `device.c`, `lcd_core.c`, `core_input.c` | `x48_display_hal.h` (`x48_lcd_state_t`, `x48_fe_present_lcd`, `poll`/`wait`, `x48_core_key_event`) | Zone 3A `src/frontend/gtk3/*.vala` + `x48_faceplate_data.{h,c}` + `faceplate_layout.h` (100% shared across all 7 platforms) |
| `emulate.c` (`OUT=C` bit 3 edge transition) | `x48_audio_hal.h` (`x48_hal_audio_init/shutdown`, `set_level`, `set_muted`) | `hal/Linux/audio_linux.c` (Pulse/PipeWire) vs. `hal/BSD/audio_bsd.c` (OSS) vs. `hal/Windows/audio_win32.c` (WinMM) |
| `device.c`, `actions.c`, `init.c` (UART baud/TX/RX triggers) | `x48_serial_hal.h` (`x48_hal_serial_init`, `baud`, `transmit`, `receive`) | `hal/Linux/serial_linux.c` (`/dev/ptmx`) vs. `hal/BSD/serial_bsd.c` (`posix_openpt`) vs. `hal/Windows/serial_win32.c` |
| `timer.c`, `emulate.c`, `config_paths.c`, `init.c`, `main_xway48.c` | `x48_runtime_hal.h` (`monotonic_ns`, `wall_time`, `mkdir_p`, `legacy_hp48_dir`, `install_quit_signals`) | `hal/Linux/runtime_linux.c` vs. `hal/BSD/runtime_bsd.c` vs. `hal/Windows/runtime_win32.c` |

---

## 5. Complete File-by-File Diffused-to-Translated Migration Map (`x48` ➔ `XWay48`)

| Legacy `x48` Source(s) | Original X11 / OS Coupling | Zone 2 Contract (`hal/Interfaces/`) | XWay48 Purified Target |
| :--- | :--- | :--- | :--- |
| `src/x48_x11.c` (4,468 L), `src/x48_x11.h` | `XOpenDisplay`, `XCreateWindow`, `XShm`, `XNextEvent`, `KeySym`, XBM blitting | `x48_display_hal.h` | Replaced by Zone 3A modular Vala UI `src/frontend/gtk3/{*.vala,x48_faceplate_data.{h,c},faceplate_layout.h}` (GTK3 + Cairo + PangoCairo). |
| `src/lcd.c` (567 L) | `Pixmap`, `XCreateBitmapFromData`, `XCopyPlane`, `XClearArea`, `XShm` | `x48_display_hal.h` (`x48_lcd_state_t`) | Replaced by pure Zone 1 `src/core/lcd_core.c` (`131×64` RAM buffer + 6 annunciators + contrast). |
| `src/resources.{c,h}`, `src/options.{c,h}`, `src/X48.ad` | `XrmDatabase`, `XrmOptionDescRec`, `XFontStruct`, `Visual *` | *(Eliminated)* | Replaced by pure Zone 1 `src/core/cli_options.{c,h}` (`getopt_long`). |
| `src/main.c` (265 L) | `InitDisplay`, `CreateWindows`, `setitimer(ITIMER_REAL)` + `SIGALRM` | `x48_display_hal.h` + `x48_runtime_hal.h` | Replaced by `src/main_xway48.c` (zero `SIGALRM`, monotonic pacing, clean `exit_emulator()`). |
| `src/emulate.c`, `src/actions.c`, `src/device.c`, `src/memory.c`, `src/debugger.c`, `src/hp48_emu.h` | `<X11/Xlib.h>`, `refresh_display()`, `GetEvent()`, `XCloseDisplay()`, `pause()`, `clock_gettime()` | `x48_display_hal.h`, `x48_audio_hal.h`, `x48_runtime_hal.h` | Purified in-place into Zone 1 `libx48core.a` (`0` X11/GUI/OS headers; Port1/Port2 NULL-guarded). |
| `src/timer.c`, `src/init.c`, `src/romio.c` | `gettimeofday()`, `<pwd.h>`, `mkdir()`, `four[1] = 0x49` typo, `0.1.0` state version collision | `x48_runtime_hal.h` + `x48_display_hal.h` | Purified into Zone 1 (`0.6.4` state wire version, `llabs`, `==` fix, `config_paths.c` read-only migration). |
| `src/serial.c` (727 L) | `/dev/ptmx`, `grantpt`/`unlockpt`/`ptsname_r`, `<termios.h>`, `ShowConnections()` | `x48_serial_hal.h` | Moved into Zone 3B `hal/Linux/serial_linux.c`, Zone 3C `hal/BSD/serial_bsd.c`, Zone 3D `hal/Windows/serial_win32.c`. |
| `src/register.c`, `src/rpl.c`, `src/disasm.c`, `src/errors.c`, `src/dump2rom.c`, `src/mkcard.c`, `src/checkrom.c` | Already X11-free (minor GCC 16 warning fixes) | *(Pure Core)* | Compiled directly into Zone 1 `libx48core.a` & standalone CLI tools across all 3 OSes. |

---

## 6. 7-Platform Target Matrix, Incremental Execution Plan & Automated 6-Gate HAL Purity Firewall

### 6.1 7-Platform Target Matrix

| Platform # | Operating System | Compositor / Windowing | Zone 3A GUI | Zone 3 OS Driver | Deliverable |
| :---: | :--- | :--- | :---: | :---: | :--- |
| **1–3** | Linux (Debian/Ubuntu/Fedora/Arch) | `KWin` • `Mutter` • `Labwc` (Wayland) | `src/frontend/gtk3/` | `hal/Linux/` | `build/linux/xway48` (`.deb`, `.rpm`) |
| **4–6** | FreeBSD 14.x/15.x & GhostBSD | `KWin` • `Mutter` • `Labwc` (Wayland) | `src/frontend/gtk3/` | `hal/BSD/` | `build/bsd/xway48` (`.pkg`) |
| **7** | Windows `7 ⟷ 11+` (`x64`) | Native Win32 / DWM | `src/frontend/gtk3/` | `hal/Windows/` | `build/windows/xway48.exe` (NSIS) |

### 6.2 Incremental Execution Plan (Vertical Always-Compilable Moves)

- [x] **M0 (`8d6d319`):** ISA-88 Documentation Suite, `Changelogs/`, `FAT/` templates & `.gitignore`.
- [x] **M1 (`902552b`):** Saturn Core X11 excision (`libx48core.a`), GCC 16 fixes, `0.6.4` state compatibility, real-time Timer 1 fix & first live native Wayland GTK3 LCD + Smart Hybrid keyboard.
- [x] **M2 (`bba18e6`):** Full interactive 49-button HP 48SX & HP 48GX Cairo + PangoCairo faceplate, inverse mouse hit-testing, HiDPI scaling & flush 1:2 aspect-ratio snap.
- [x] **M3 (`MOC-0.0.1-HAL-001`):** Split Zone 2 into 4 pure C11 headers (`x48_{display,audio,serial,runtime}_hal.h`), purified remaining POSIX calls out of Zone 1, modularized Zone 3A into Vala (`XWay48Frontend`, `FaceplateView`, `RomManager`, `Settings`, `AboutDialog`), added 200 Hz PI-DPLL + exact 8192 Hz T1/T2 wall-clock lock, completed Zone 3B (`hal/Linux/`), Zone 3C (`hal/BSD/`), and Zone 3D (`hal/Windows/`), and verified all 7 builder scripts (`BuildDeb`, `BuildRpm`, `BuildPkg`, `BuildNsis`) with 6-Gate HAL Purity Firewall GREEN.
- [x] **M4 (`v0.0.4` — Interface & Backend Gluing and Alpha Era Closure):** Consolidated `File → Preferences…` & `File | Edit | Help`, unified 500 Hz (`T = 2 ms`) synchronized Saturn clock, pure-mono SPSC 3-OS audio + 4-WAV reference kit, zero-timer `KEYSTATE`/`KEYBUFFER` `Paste Numbers` / `Paste String & Command` & `DemoLine[]` `EasterEgg`, 3-OS Single-Instance lock, per-ROM FNV-1a hashed RAM state slots, monolithic 8-language `GResource` i18n (`101/101`), 31-chapter offline-illustrated `USER_GUIDE.md` (58 LCD PNGs), archived legacy `x48` sources into `Documentation/Historic/x48_upstream/`, and closed **`FAT 0.0.4` at `175/175` (`100.0%`: `83 [ok] | 85 [ko->ok]` across `14` unique FAT test IDs `| 7 [ko->imp]`, `0 [ko]` • `40` lifetime unique bugs squashed)**.
- [x] **M5 (`v0.1.0` — Public Beta 1):** Promoted qualified 7-platform baseline to **Public Beta 1 (`v0.1.0`)**, built all 3-OS deliverables (`.deb`, `.rpm`, `.pkg`, Zero-DLL `.exe` + NSIS), cut active `FAT 0.1.0` (`168 [ok]` Phase B.1 + `7 [ko->test]` Phase B.3 carry-over on `4.1` deferred to Beta 2), and opened community field testing through December 2026 ahead of Beta 2 (`v0.2.0`, March 2027) and Stable `v1.0.0`.

### 6.3 Automated 6-Gate Dual-Zone HAL Purity Firewall (Enforced in All Builders)

```bash
# Enforced automatically in BuildBin.sh, BuildBsd.sh & BuildWin.sh before compiling:
# Gate 1: Zero X11 headers anywhere in active Zone 1, Zone 2, Zone 3A, or Zone 3B/3C/3D
# Gate 2: Zero GTK/Cairo/Pango/Wayland/Pulse/OSS/Win32/termios/pwd headers in Zone 1 (src/core/)
# Gate 3: Pure ISO C11 (<stdint.h>, <stdbool.h>, <stddef.h>) only in Zone 2 (hal/Interfaces/)
# Gate 4: Zero OS driver headers or #ifdef _WIN32/__FreeBSD__ in Zone 3A (src/frontend/gtk3/)
# Gate 5: Zero direct libX11 / libXext linkage on Linux & FreeBSD (readelf -d)
# Gate 6: Evergreen stock Windows OS DLL allowlist only on Windows (objdump -p)
```
