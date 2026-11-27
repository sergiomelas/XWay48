# XWay48 V0.1.0 Detailed Technical Changelog

Release Milestone: **V0.1.0** (Phase 1 — Design-Before-Build ISA-88 Architecture Freeze & M0 Core Isolation)  
Upstream Baseline: Classic `x48` (Legacy X11/Xlib — Eddie C. Dost / G. Allen Morris III)  
Release Date: 2026-11-28 *(WIP — Documentation Freeze Complete, M0 Core Isolation Pending)*  
Author & Maintainer: Sergio Melas (sergiomelas@gmail.com)

---

## 1. 🏛️ (ISA-88 Governance) Design-Before-Build Documentation Suite (`MOC-0.1.0-ARCH-001`)

- **Master 3-Zone Architecture Specifications (`Documentation/Architecture/`):**
  - `README.md` (`DOC-ARCH-MASTER-001` Rev 1.0): Formalized the 3-Zone Dichotomic Architecture (`Zone 1` Pure Saturn Core `src/core/`, `Zone 2` Frozen Boundary Translator `hal/Interfaces/x48_frontend.h`, `Zone 3` Native GTK3+Cairo Wayland Frontend & OS Drivers), Zero-Hack Engineering Mandate, `v0.1.0`–`v0.6.0+` milestone roadmap, and 5-Gate Dual-Zone HAL Purity Firewall.
  - `SATURN_CORE_ENGINE.md` (`DOC-ARCH-CORE-002`): Specified Zone 1 decoupling, pure `lcd_core.c` 131×64 framebuffer + 6-annunciator extraction, monotonic pacing (replacing `SIGALRM`/`pause()`), and GCC 16 / C11 modernization.
  - `HAL_FRONTEND_GTK3.md` (`DOC-ARCH-FE-003`): Frozen Zone 2 `x48_frontend.h` contract and Zone 3 GTK3 + Cairo native Wayland rendering, SX/GX faceplate, HiDPI scaling, and 3-compositor contract matrix (`KWin`, `Mutter`, `Labwc`).
  - `HAL_AUDIO_AND_IO.md` (`DOC-ARCH-IO-004`): Specified HP 48 beeper (`saturn.OUT[2] & 0x8`), Unix98 PTY serial links, XDG paths (`~/.config/xway48/`, `~/.local/share/xway48/`), and **100% read-only migration from legacy `~/.hp48/`**.
  - `HAL_LINUX_BACKEND.md` (`DOC-ARCH-LIN-005`), `HAL_BSD_BACKEND.md` (`DOC-ARCH-BSD-006`), `HAL_WINDOWS_BACKEND.md` (`DOC-ARCH-WIN-007`): Established full 3-OS architectural symmetry (Linux Wayland primary + FreeBSD & Zero-DLL Windows plug-in blueprints).
- **Historic Audit & User Guide:**
  - `Documentation/Historic/x48_x11_to_wayland_report_en.md`: Recorded the complete 24,157-line X11 coupling map and GCC 16.2.0 compiler defect audit.
  - `Documentation/USER_GUIDE.md`: Initial `v0.1.0` user manual and keyboard reference.
- **ISA-88 Qualification Infrastructure (`FAT/`):**
  - Created `FAT/Template/FAT Template.txt` (3-compositor Linux Wayland protocol) and `FAT/XWAY48_LIFETIME_BUG_REGISTER.md`.

---

## 2. 🔧 (Planned — M0 Core Isolation & Meson Build)

- *Pending Maintainer OK for M0:*
  - Introduce `meson.build` (`libx48core.a` + `dump2rom`, `mkcard`, `checkrom`, and M0 stub `xway48`).
  - Create `hal/Interfaces/x48_frontend.h`, `src/core/lcd_core.c`, and `src/core/cli_options.{c,h}` (`getopt_long`).
  - Excise `<X11/*>` includes from Zone 1 core files and fix GCC 16 defects (`src/serial.c`, `src/romio.c:89`, `src/init.c`, `src/rpl.c`).
