# 🧮 XWay48 — Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Current Version:** `v0.0.4` (`M4 Finalization` — **Alpha · Pending FAT**)  
> **License:** GNU General Public License v3.0 or later ([`COPYING`](COPYING))  
> **Upstream Heritage:** Modernized from classic X11 `x48` (`0.6.4`) by Eddie C. Dost and G. Allen Morris III.  
> *Trademark Notice: HP and HP 48SX/48GX are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project and does not bundle proprietary HP ROM images.*

![XWay48 Alpha Release Banner](Alpha%20Release%20Pic%20-%20github.png)

**XWay48** is a native **Wayland** and **Multi-OS** HP 48SX / HP 48GX Saturn calculator emulator engineered with a strict **Deep 3-Zone / 4-Contract ISO C11 Hardware Abstraction Layer (`MOC-0.0.1-HAL-001`)**. It runs natively across **7 target platforms**:
- **Linux Wayland:** KDE Plasma 6 (`KWin`), GNOME Shell (`Mutter`), `Labwc` (`wlroots`) — zero `libX11` / `libXext` direct linkage.
- **FreeBSD 14.x / 15.x & GhostBSD Wayland:** `KWin`, `Mutter`, `Labwc` — native OSS `/dev/dsp`, zero `/proc`/`/sys`.
- **Windows `7 ⟷ 11+` (`x64`):** 100% self-contained **Zero-DLL static PE32+ monolith** (`xway48.exe`) + 64-bit NSIS installer, cross-compiled on Linux.

> [!NOTE]
> **Alpha Status — Pending FAT:** Prebuilt `v0.0.4` deliverables pass all 6 automated HAL Purity Firewall gates across Linux, FreeBSD, and Windows; formal 7-platform ISA-88 live Factory Acceptance Testing ([`FAT/2026-11-28 FAT 0.0.3.txt`](FAT/2026-11-28%20FAT%200.0.3.txt)) is currently **Pending**.

---

## ✨ Key Features (`v0.0.4`)

- **Authentic 49-Button HP 48SX & HP 48GX Vector Faceplate:** Sculpted 3D keycaps, PangoCairo full Unicode typography (`▲ ▼ ◀ ▶ ← ↰ ↱ √ − → ∂ ∫ Σ π ∠ ↵`), `CAIRO_FILTER_NEAREST` `131×64` LCD + 6 XBM annunciators, exact inverse hit-testing across any window size and fractional HiDPI scale (`100%`–`200%`).
- **200 Hz Sleep-Controlled PI-DPLL & Exact Real-Time Clock:** Hardware-accurate Saturn pacing (`File → Preferences…`) with **0.0 s drift** against host wall clock (`-40 SF` to display the clock) and ~0% idle CPU in `SHUTDN`.
- **First-Run ROM Setup Wizard, Switch ROM & Per-ROM Persistent RAM:** Built-in library (`<data_dir>/roms/`) offering one-click download & auto-install of official `gxrom-r.zip` / `sxrom-j.zip` from `hpcalc.org` (using native in-process `WinHTTP` + `zlib` on Windows, `fetch`/`curl` on FreeBSD/Linux) or local `.rom`/`.zip` import + Drag & Drop, plus `File → Switch ROM ▸` with isolated per-ROM RAM state slots (`<data_dir>/states/`).
- **100% Read-Only Legacy `~/.hp48/` Migration & `0.6.4` State Compatibility:** Copies classic `x48` state files into `~/.local/share/xway48/` (`%LOCALAPPDATA%\xway48\` on Windows) without ever modifying `~/.hp48/`.
- **Desktop Integration & Single-Instance Protection:** Unique `Gtk.Application` + `GLib.Menu` Global Menu (`File | Edit | Help`), compact single-card `File → Preferences…`, live Frameless Mode (including official Wayland `gdk_wayland_window_announce_csd/ssd()`), bezel drag-to-move, right-click LCD frameless toggle, Smart Hybrid keyboard (PC `Shift` stays pure), clipboard Level 1 copy/paste, embedded offline-illustrated User Guide (`Help → User Guide…`), 8 in-RAM languages (`GResource`), kernel single-instance lock, and lock-free SPSC audio beeper (PipeWire/PulseAudio, OSS, WinMM).

---

## 📸 Live Emulated ROM Gallery & Quick Command Examples

Every figure below is an original lossless capture rendered headlessly by XWay48's own Saturn core (`libx48core`) running user-supplied ROM images — see [`Documentation/USER_GUIDE.md`](Documentation/USER_GUIDE.md) (58 visual figures + complete command dictionary) and [`Documentation/User Guide Generated Pictures/README.md`](Documentation/User%20Guide%20Generated%20Pictures/README.md) for the reproducible capture pipeline.

| RPN Stack & Live RTC Clock (`HP 48SX ROM`) | 2D EquationWriter Symbolic Solution (`HP 48SX ROM`) |
| :---: | :---: |
| ![RPN Stack and Live Clock](Documentation/User%20Guide%20Generated%20Pictures/ch06_rpn_step2_result.png) | ![2D EquationWriter Quadratic Formula](Documentation/User%20Guide%20Generated%20Pictures/ch16_eqw_step2_2d_view.png) |
| `-40 SF` • `470 INV 1000 INV + INV` → `319.7279 Ω` | `'A*X^2+B*X+C' 'X' QUAD` → `▼ VIEW` |

| 2D `FUNCTION` Plot & `ZOOM`/`FCN` Bar (`HP 48SX ROM`) | Built-In Equation Library (`HP 48GX ROM`) |
| :---: | :---: |
| ![2D Cubic Function Plot](Documentation/User%20Guide%20Generated%20Pictures/ch18_plot_func_step2_cubic.png) | ![HP 48GX Equation Library](Documentation/User%20Guide%20Generated%20Pictures/ch27_gx_eqnlib_step1_domains.png) |
| `'X^3/4-2*X' STEQ FUNCTION ERASE DRAW` | `EQNLIB` *(300+ engineering equations across 15 domains)* |

| 3D `WIREFRAME` Saddle Surface (`HP 48GX ROM`) | ODE `SLOPEFIELD` Direction Field (`HP 48GX ROM`) |
| :---: | :---: |
| ![HP 48GX 3D Wireframe Saddle](Documentation/User%20Guide%20Generated%20Pictures/ch27_gx_3d_step2_saddle.png) | ![HP 48GX Slopefield Plot](Documentation/User%20Guide%20Generated%20Pictures/ch27_gx_3d_slopefield.png) |
| `'(X^2-Y^2)/2' STEQ WIREFRAME ERASE DRAW` | `'-X/Y' STEQ SLOPEFIELD ERASE DRAW` |

---

## 📦 Prebuilt Deliverables & Installation

See [`build/README.md`](build/README.md) and [`builders/README.md`](builders/README.md) for full details.

| Operating System | Deliverables (`build/`) | Firewall Verification |
| :--- | :--- | :--- |
| **Linux (`x86_64`)** | `build/linux/xway48`, `xway48_0.0.4_amd64.deb`, `xway48-0.0.4-1.x86_64.rpm` | Gates 1–5 **GREEN** (`0` `libX11`/`libXext`) |
| **FreeBSD 14/15 (`amd64`)** | `build/bsd/xway48`, `xway48-0.0.4.pkg` | Gates 1–5 **GREEN** (`0` `libX11`, `0` `/proc`/`/sys`) |
| **Windows `7 ⟷ 11+` (`x64`)** | `build/windows/xway48.exe`, `XWay48-0.0.4-Setup.exe` | Gates 1–4 + Gate 6 **Zero-DLL GREEN** |

### Quick Build Commands (Run Sequentially)
```bash
# Linux (.deb + .rpm)
XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh
XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh

# Windows (Zero-DLL PE32+ monolith + 64-bit NSIS installer, cross-built on Linux)
./builders/windows/BuildNsis.sh

# FreeBSD (run natively on FreeBSD 14.x / 15.x / GhostBSD)
./builders/bsd/BuildPkg.sh
```

---

## 📚 Documentation, Architecture & ISA-88 Qualification

- **User Manual & Keyboard Reference:** [`Documentation/USER_GUIDE.md`](Documentation/USER_GUIDE.md)
- **Master Architecture Specification (7 Specs):** [`Documentation/Architecture/README.md`](Documentation/Architecture/README.md)
- **Detailed Technical Changelogs:**
  - [`Changelogs/CHANGELOG_v0.0.0.md`](Changelogs/CHANGELOG_v0.0.0.md) (`M0` — Architecture Freeze)
  - [`Changelogs/CHANGELOG_v0.0.1.md`](Changelogs/CHANGELOG_v0.0.1.md) (`M1` — Core Isolation & First Live Wayland LCD)
  - [`Changelogs/CHANGELOG_v0.0.2.md`](Changelogs/CHANGELOG_v0.0.2.md) (`M2` — 49-Button SX/GX Faceplate, HiDPI & Resize)
  - [`Changelogs/CHANGELOG_v0.0.3.md`](Changelogs/CHANGELOG_v0.0.3.md) (`M3` — 4-Contract C11 HAL, Modular Vala UI, ROM Manager, PI-DPLL & 3-OS Packaging)
  - [`Changelogs/CHANGELOG_v0.0.4.md`](Changelogs/CHANGELOG_v0.0.4.md) (`M4` — Interface & Backend Gluing, Per-ROM RAM Slots, Single-Instance, 8-Lang i18n & Illustrated User Guide)
- **ISA-88 Qualification & Bug Register:**
  - [`FAT/2026-11-28 FAT 0.0.3.txt`](FAT/2026-11-28%20FAT%200.0.3.txt) (7-Platform FAT Protocol — `140` tests)
  - [`FAT/XWAY48_LIFETIME_BUG_REGISTER.md`](FAT/XWAY48_LIFETIME_BUG_REGISTER.md)

---

## 🌍 Localization & Call for Translators

XWay48 embeds **8 languages directly in RAM via GLib `GResource`** (`en`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `zh_CN` — `100/100` strings, `100%` coverage, zero external `/usr/share/locale/` files) plus an embedded browser-rendered multilingual **User Guide** (`Help → User Guide…`, 58 offline LCD figures) with automatic online translation.

- **Call for Translators (`po/generate_translations.py`):** Add or refine languages directly in the structured Python dictionary in [`po/generate_translations.py`](po/generate_translations.py) (see [`po/README.md`](po/README.md)). Adding a new language requires modifying **only** that single file — the Linux, FreeBSD, and Windows builders discover and embed it automatically.

---

## 🔐 Code Signing Policy

Free open-source code signing for official Windows releases is planned via [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org). Official signed binaries will be built reproducibly from this public repository via GitHub Actions; no private signing keys are ever stored in source control.
