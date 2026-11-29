# 🧮 XWay48 — Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Current Version:** `v0.1.0` (**Public Beta 1** — **100% FAT Qualified · 7 Platforms**)  
> **License:** GNU General Public License v3.0 or later ([`COPYING`](COPYING))  
> **Upstream Heritage:** Modernized from classic X11 `x48` (`0.6.4`) by Eddie C. Dost and G. Allen Morris III.  
> *Trademark Notice: HP and HP 48SX/48GX are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project and does not bundle proprietary HP ROM images.*

![XWay48 Beta 1 Release Banner](Beta%20Release%20Pic%20-%20github.png)

**XWay48** is a native **Wayland** and **Multi-OS** HP 48SX / HP 48GX Saturn calculator emulator engineered with a strict **Deep 3-Zone / 4-Contract ISO C11 Hardware Abstraction Layer (`MOC-0.0.1-HAL-001`)**. It runs natively across **7 target platforms**:
- **Linux Wayland:** KDE Plasma 6 (`KWin`), GNOME Shell (`Mutter`), `Labwc` (`wlroots`) — zero `libX11` / `libXext` direct linkage.
- **FreeBSD 14.x / 15.x & GhostBSD Wayland:** `KWin`, `Mutter`, `Labwc` — native OSS `/dev/dsp`, zero `/proc`/`/sys`.
- **Windows `7 ⟷ 11+` (`x64`):** 100% self-contained **Zero-DLL static PE32+ monolith** (`xway48.exe`) + 64-bit NSIS installer, cross-compiled on Linux.

> [!NOTE]
> **🚀 Public Beta 1 (`v0.1.0`) — Alpha `v0.0.4` Qualified (`175/175`: `83 [ok]` + `85 [ko->ok]` across `14` unique FAT test IDs + `7 [ko->imp]`, `0 [ko]` • `40` lifetime unique bugs squashed):** Prebuilt `v0.1.0` deliverables pass all 6 automated HAL Purity Firewall gates across Linux, FreeBSD, and Windows. Active Beta 1 FAT ([`FAT/2026-11-29 FAT 0.1.0.txt`](FAT/2026-11-29%20FAT%200.1.0.txt)): **`168 [ok]`** consolidated (Phase B.1) + **`7 [ko->test]`** Phase B.3 carry-over (`4.1` minor polish deferred to Beta 2), `0 [ko]`. **Public Beta 1 is now open for community field testing and bug reports through December 2026**, followed by **Beta 2 in March 2027** and **`v1.0.0` Stable Release** — see [**Project Roadmap & Milestones**](#-project-roadmap--milestones). Native speakers are also warmly invited to review or contribute translations — see [**Call for Translators**](#-localization--call-for-translators)!

---

## ✨ Key Features (`v0.1.0` Beta 1)

- **Authentic 49-Button HP 48SX & HP 48GX Vector Faceplate:** Sculpted 3D keycaps, PangoCairo full Unicode typography (`▲ ▼ ◀ ▶ ← ↰ ↱ √ − → ∂ ∫ Σ π ∠ ↵`), `CAIRO_FILTER_NEAREST` `131×64` LCD + 6 XBM annunciators, exact inverse hit-testing across any window size and fractional HiDPI scale (`100%`–`200%`).
- **500 Hz Sleep-Controlled PI-DPLL & Exact Real-Time Clock:** Unified synchronized Saturn master clock (`File → Preferences…`) with **0.0 s drift** against host wall clock (`-40 SF` to display the clock) and ~0% idle CPU in `SHUTDN`.
- **First-Run ROM Setup Wizard, Switch ROM & Per-ROM Persistent RAM:** Built-in library (`<data_dir>/roms/`) offering one-click download & auto-install of official `gxrom-r.zip` / `sxrom-j.zip` from `hpcalc.org` (using native in-process `WinHTTP` + `zlib` on Windows, `fetch`/`curl` on FreeBSD/Linux) or local `.rom`/`.zip` import + Drag & Drop, plus `File → Switch ROM ▸` with isolated per-ROM RAM state slots (`<data_dir>/states/`).
- **100% Read-Only Legacy `~/.hp48/` Migration & `0.6.4` State Compatibility:** Copies classic `x48` state files into `~/.local/share/xway48/` (`%LOCALAPPDATA%\xway48\` on Windows) without ever modifying `~/.hp48/`.
- **Desktop Integration & Single-Instance Protection:** Unique `Gtk.Application` + `GLib.Menu` Global Menu (`File | Edit | Help`), compact single-card `File → Preferences…`, live Frameless Mode (including official Wayland `gdk_wayland_window_announce_csd/ssd()`), bezel drag-to-move, right-click LCD frameless toggle, Smart Hybrid keyboard (PC `Shift` stays pure), zero-timer hardware-handshaked clipboard Level 1 copy / Paste Numbers / Paste String & Command (Unicode, Full ASCII `<< >> ->`, Classic HP 48 / Kermit `\<< \>> \->`), embedded offline-illustrated User Guide (`Help → User Guide…`), 9 in-RAM languages (`GResource`), kernel single-instance lock, and pure-mono lock-free SPSC audio beeper (PipeWire/PulseAudio, OSS, WinMM).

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
| **Linux (`x86_64`)** | `build/linux/xway48`, `xway48_0.1.0_amd64.deb`, `xway48-0.1.0-1.x86_64.rpm` | Gates 1–5 **GREEN** (`0` `libX11`/`libXext`) |
| **FreeBSD 14/15 (`amd64`)** | `build/bsd/xway48`, `xway48-0.1.0.pkg` | Gates 1–5 **GREEN** (`0` `libX11`, `0` `/proc`/`/sys`) |
| **Windows `7 ⟷ 11+` (`x64`)** | `build/windows/xway48.exe`, `XWay48-0.1.0-Setup.exe` | Gates 1–4 + Gate 6 **Zero-DLL GREEN** |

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

## 🗺️ Project Roadmap & Milestones

> 🏛️ **MILESTONE CLOSURE — END OF THE ALPHA ERA (`v0.0.0 ➔ v0.0.4`) & LAUNCH OF PUBLIC BETA 1 (`v0.1.0`):**  
> Following the `100.0%` 7-platform ISA-88 qualification of `v0.0.4` ([`FAT/2026-11-29 FAT 0.0.4.txt`](FAT/2026-11-29%20FAT%200.0.4.txt): **`83 [ok]` + `85 [ko->ok]` across `14` unique FAT test IDs + `7 [ko->imp]` (`4.1`), `0 [ko]` • `40` lifetime unique bugs squashed**) across Linux Wayland, FreeBSD Wayland, and Windows `7 ⟷ 11+`, the foundational **Alpha Engineering Era (`M0–M4`)** is officially **CLOSED**. XWay48 now enters the **Public Beta Era (`v0.1.0` — Beta 1)**! 🚀

- [x] **Phase 0–4 (Completed — Alpha Era `v0.0.0 ➔ v0.0.4`): Architecture Freeze, 3-Zone ISO C11 HAL, Modular Vala UI, 500 Hz Synchronized Core & 7-Platform Qualification**
  - [x] `M0 (v0.0.0)`: Master Architecture Freeze (`DOC-ARCH-MASTER-001` & 6 governing domain specifications).
  - [x] `M1 (v0.0.1)`: Pure ISO C11 Saturn Core isolation (`libx48core.a`), zero X11 linkage, first live Wayland LCD & 8192 Hz RTC wall-clock lock (`0.0 s` drift).
  - [x] `M2 (v0.0.2)`: Full interactive 49-button HP 48SX/48GX vector faceplate, PangoCairo Unicode typography, fractional HiDPI scaling (`100%–200%`), and locked 1:2 aspect resize.
  - [x] `M3 (v0.0.3)`: Frozen 4-contract ISO C11 HAL (`hal/Interfaces/`), ROM Library & `hpcalc.org` Wizard, official Wayland Frameless CSD/SSD (`gdk_wayland_window_announce_csd/ssd()`), and unified 3-OS builders (`.deb`, `.rpm`, `.pkg`, Zero-DLL Windows NSIS).
  - [x] `M4 (v0.0.4)`: Unified 500 Hz (`T = 2 ms`) synchronized Saturn master clock, pure-mono lock-free SPSC 3-OS audio + 4-WAV verification kit, zero-timer `KEYSTATE`/`KEYBUFFER` `Paste Numbers` & `Paste String / Command` (Unicode, Full ASCII & Kermit), per-ROM isolated RAM slots, kernel single-instance lock, 8-language `GResource` i18n (`101/101` strings), 31-chapter offline-illustrated User Guide (58 LCD figures), and **`100.0%` 7-platform ISA-88 FAT sign-off (`83 [ok] | 85 [ko->ok]` across `14` unique FAT test IDs `| 7 [ko->imp]`, `0 [ko]` • `40` lifetime unique bugs squashed)**.
- [x] **Phase 5 (Active — November 2026 ➔ December 2026): XWay48 Public Beta 1 (`v0.1.0`)**
  - [x] Official launch of **Public Beta 1 (`v0.1.0`)** across **Linux Wayland** (`.deb`/`.rpm`), **FreeBSD** (`.pkg`), and **Windows `7 ⟷ 11+`** (Zero-DLL monolith & 64-bit NSIS installer), with Phase B FAT baseline ([`FAT/2026-11-29 FAT 0.1.0.txt`](FAT/2026-11-29%20FAT%200.1.0.txt): `168 [ok]` + `7 [ko->test]` carry-over on `4.1` deferred to Beta 2).
  - [ ] Community field testing, bug-report triage, and native-speaker translation verification across all 7 target platforms through **December 31, 2026**.
- [ ] **Phase 6 (Planned — January 2027 ➔ March 2027): XWay48 Public Beta 2 (`v0.2.0`)**
  - [ ] Incorporate community bug fixes, ergonomics/UX refinements, and any platform-specific polish discovered during Beta 1.
  - [ ] Feature freeze & full 7-platform ISA-88 re-qualification in **March 2027** ahead of `1.0.0`.
- [ ] **Phase 7 (Planned — 2027): XWay48 `1.0.0` Stable Release**
  - [ ] First production-stable **`v1.0.0`** release across Linux Wayland (`KWin`, `Mutter`, `Labwc`), FreeBSD (`KWin`, `Mutter`, `Labwc`), and Windows (`7 ⟷ 11+`, with official open-source code signing via SignPath.io).

---

## 📚 Documentation, Architecture & ISA-88 Qualification

- **User Manual & Keyboard Reference:** [`Documentation/USER_GUIDE.md`](Documentation/USER_GUIDE.md)
- **Master Architecture Specification (7 Specs):** [`Documentation/Architecture/README.md`](Documentation/Architecture/README.md) & [`hal/README.md`](hal/README.md)
- **Contributing & PR Qualification Policy:** [`CONTRIBUTING.md`](CONTRIBUTING.md)
- **Detailed Technical Changelogs:**
  - [`Changelogs/CHANGELOG_v0.0.0.md`](Changelogs/CHANGELOG_v0.0.0.md) (`M0` — Architecture Freeze)
  - [`Changelogs/CHANGELOG_v0.0.1.md`](Changelogs/CHANGELOG_v0.0.1.md) (`M1` — Core Isolation & First Live Wayland LCD)
  - [`Changelogs/CHANGELOG_v0.0.2.md`](Changelogs/CHANGELOG_v0.0.2.md) (`M2` — 49-Button SX/GX Faceplate, HiDPI & Resize)
  - [`Changelogs/CHANGELOG_v0.0.3.md`](Changelogs/CHANGELOG_v0.0.3.md) (`M3` — 4-Contract C11 HAL, Modular Vala UI, ROM Manager, PI-DPLL & 3-OS Packaging)
  - [`Changelogs/CHANGELOG_v0.0.4.md`](Changelogs/CHANGELOG_v0.0.4.md) (`M4` — Interface & Backend Gluing, 500 Hz Clock, Zero-Timer Clipboard Paste, 8-Lang i18n & Illustrated User Guide)
  - [`Changelogs/CHANGELOG_v0.1.0.md`](Changelogs/CHANGELOG_v0.1.0.md) (**Public Beta 1** — End of Alpha Era & First Public Multi-OS Beta Release)
- **ISA-88 Qualification & Bug Register:**
  - [`FAT/2026-11-29 FAT 0.1.0.txt`](FAT/2026-11-29%20FAT%200.1.0.txt) (Active 7-Platform Beta 1 FAT — `168 [ok]` + `7 [ko->test]` Phase B.3 deferred Beta 2)
  - [`FAT/2026-11-29 FAT 0.0.4.txt`](FAT/2026-11-29%20FAT%200.0.4.txt) (Frozen M4 FAT — `175/175`: `83 [ok] | 85 [ko->ok]` across `14` unique FAT test IDs `| 7 [ko->imp]`)
  - [`FAT/XWAY48_LIFETIME_BUG_REGISTER.md`](FAT/XWAY48_LIFETIME_BUG_REGISTER.md) (`41` lifetime unique bugs: `40 [ko->ok]` + `1 [ko->imp]`)

---

## 🌍 Localization & Call for Translators

XWay48 embeds **9 languages directly in RAM via GLib `GResource`** (`en`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru`, `zh_CN` — `102/102` strings, `100%` coverage, zero external `/usr/share/locale/` files) plus an embedded browser-rendered multilingual **User Guide** (`Help → User Guide…`, 58 offline LCD figures) with automatic online translation.

- **Community Translators & Contributors:**
  - **[@sfs-pra](https://github.com/sfs-pra) (sfs):** Russian (**Русский**, `ru`) localization (`102/102` strings, `100%`).
- **Call for Translators (`po/generate_translations.py`):** Native speakers are warmly invited to review existing translations or add new languages directly in the structured Python dictionary in [`po/generate_translations.py`](po/generate_translations.py) (see [`po/README.md`](po/README.md)), or open a PR / Issue on GitHub! Adding a new language requires modifying **only** that single file — the Linux, FreeBSD, and Windows builders discover and embed it automatically.

---

## 🔐 Code Signing Policy

Free open-source code signing for official Windows releases is planned via [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org). Official signed binaries will be built reproducibly from this public repository via GitHub Actions; no private signing keys are ever stored in source control.
