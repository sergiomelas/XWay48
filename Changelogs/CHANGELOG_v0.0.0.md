# XWay48 V0.0.0 (M0 — Repository Structure, Upstream Forensic Audit & Design-Before-Build ISA-88 Architecture Freeze) Detailed Technical Changelog

> [!NOTE]
> **🏛️ ISA-88 GOVERNANCE MILESTONE: `v0.0.0` (M0 — Commit `8927122`, `2026-11-28`)**  
> Establishes the clean baseline import of upstream `x48` (`0.6.4`), archives the complete X11-to-Wayland & GCC 16 forensic coupling audit, freezes the **Design-Before-Build 3-Zone Dichotomic Architecture Suite (`Documentation/Architecture/`)**, and creates the ISA-88 qualification infrastructure (`FAT/`, `Changelogs/`, `USER_GUIDE.md`) prior to modifying a single line of Saturn CPU code.

Release Series: **V0.0.x Series (M0–M3 Architecture & Multi-OS Bring-Up)**  
Current Milestone: **V0.0.0 (`M0` — Repo Structure Creation & ISA-88 Design-Before-Build Freeze)**  
Upstream Baseline: **Classic `x48` `0.6.4`** (Legacy X11/Xlib — Eddie C. Dost / G. Allen Morris III, GPL)  
Status: **CONCLUDED (`8927122`)**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001`)
- [`Documentation/Architecture/SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) (`DOC-ARCH-CORE-002`)
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003`)
- [`Documentation/Architecture/HAL_AUDIO_AND_IO.md`](../Documentation/Architecture/HAL_AUDIO_AND_IO.md) (`DOC-ARCH-IO-004`)
- [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) (`DOC-ARCH-LIN-005`)
- [`Documentation/Architecture/HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) (`DOC-ARCH-BSD-006`)
- [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md) (`DOC-ARCH-WIN-007`)

---

## 1. 🔍 Upstream `x48` (`0.6.4`) Forensic Coupling Audit (`Documentation/Historic/`)

- **Why (Problem / Root Cause):**
  - Classic `x48` (`0.6.4`) was engineered in 1994–2005 around raw Xlib (`<X11/Xlib.h>`, `XShm`, `XrmDatabase`, `Pixmap`, `XCopyPlane`), legacy `setitimer(ITIMER_REAL)` + `SIGALRM` + `pause()` pacing, and Autotools (`xmkmf` / `configure.ac`). On modern Linux Wayland desktops (KDE Plasma 6 / GNOME Shell / Labwc) it requires XWayland, fails fractional HiDPI scaling, and does not compile cleanly on GCC 16.2.0 (`-std=gnu11`).
  - Attempting an ad-hoc port without mapping every X11/POSIX dependency first would cause X11/GTK/OS header leaks inside the Saturn emulator core and prevent future FreeBSD and Windows builds.
- **How (Technical Implementation):**
  - Imported the unmodified upstream `x48` `0.6.4` source tree (`src/`, `romdump/`, `doc/`, `COPYING`) as the verifiable baseline.
  - Audited all 24,157 lines of legacy C code and archived the complete coupling map and GCC 16 compiler defect inventory in [`Documentation/Historic/x48_x11_to_wayland_report_en.md`](../Documentation/Historic/x48_x11_to_wayland_report_en.md) and [`Documentation/Historic/README.md`](../Documentation/Historic/README.md).
  - Logged the 3 baseline upstream defects (`UPSTREAM-001`: `src/romio.c:89` assignment `=` instead of `==`; `UPSTREAM-002`: `src/serial.c` implicit PTY declarations under GCC 16; `UPSTREAM-003`: GCC 16 pointer-sign & dangling-else warnings) in [`FAT/XWAY48_LIFETIME_BUG_REGISTER.md`](../FAT/XWAY48_LIFETIME_BUG_REGISTER.md).
- **Result (Outcome):**
  - Complete file-by-file visibility into every X11 symbol (`src/x48_x11.c`, `src/lcd.c`, `src/resources.c`, `src/options.c`, `src/main.c`) and clean separation plan before touching any code.

---

## 2. 🏛️ Design-Before-Build 3-Zone Architecture Specification Suite (`Documentation/Architecture/`)

- **Why (Problem / Root Cause):**
  - ISA-88 engineering governance mandates freezing the architectural topology, boundary contracts, and firewall gates **before** writing implementation code so that Core, Frontend, and OS drivers cannot cross-contaminate.
- **How (Technical Implementation):**
  - Authored the 7-document specification suite under `Documentation/Architecture/`:
    - `README.md` (`DOC-ARCH-MASTER-001`, 172 L): Formalized the **3-Zone Dichotomic HAL Topology** (`Zone 1` pure ISO C11 Saturn Core `libx48core.a`, `Zone 2` frozen pure C11 boundary translators `hal/Interfaces/`, `Zone 3` native GTK3+Cairo frontend & isolated OS drivers), Zero-Hack Mandate, and automated HAL Purity Firewall gates.
    - `SATURN_CORE_ENGINE.md` (`DOC-ARCH-CORE-002`, 61 L): Defined `lcd_core.c` pure `131×64` VRAM extraction, monotonic pacing (banning `SIGALRM`/`pause()`), and `0.6.4` state preservation.
    - `HAL_FRONTEND_GTK3.md` (`DOC-ARCH-FE-003`, 106 L): Defined the Zone 2 display/input contract, 49-button SX/GX faceplate rendering, HiDPI scaling, and multi-compositor windowing matrix.
    - `HAL_AUDIO_AND_IO.md` (`DOC-ARCH-IO-004`, 45 L): Specified lock-free beeper audio (`OUT[2]` bit 3), PTY serial links, XDG storage paths, and **100% read-only legacy `~/.hp48/` migration**.
    - `HAL_LINUX_BACKEND.md`, `HAL_BSD_BACKEND.md`, `HAL_WINDOWS_BACKEND.md`: Established 3-OS architectural symmetry from day one (Linux Wayland primary + FreeBSD & Zero-DLL Windows plug-ins).
  - Authored initial [`Documentation/USER_GUIDE.md`](../Documentation/USER_GUIDE.md) (106 L).
- **Result (Outcome):**
  - Approved Design-Before-Build architectural baseline ready for M1 (`v0.0.1`) Core Isolation with zero ambiguity on zone boundaries.

---

## 3. 🧪 ISA-88 Qualification & Repository Hygiene Setup

- **Why (Problem / Root Cause):**
  - Multi-compositor validation requires a reproducible FAT protocol, indelible defect register, and strict Git hygiene preventing build artifacts or proprietary HP ROM images from entering version control.
- **How (Technical Implementation):**
  - Created `FAT/Template/FAT Template.txt` (160 L), `FAT/XWAY48_LIFETIME_BUG_REGISTER.md` (46 L), `Changelogs/`, and `.gitignore`.
- **Result (Outcome):**
  - Clean initial repository commit `8927122` establishing full ISA-88 traceability from M0 onward.
