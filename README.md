# 🧮 XWay48 — Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Current Version:** `v0.0.3` (`M3 Bring-Up` — Ready for 7-Platform ISA-88 FAT Qualification)  
> **License:** GNU General Public License v3.0 or later ([`COPYING`](COPYING))  
> **Upstream Heritage:** Modernized from classic X11 `x48` (`0.6.4`) by Eddie C. Dost and G. Allen Morris III.  
> *Trademark Notice: HP and HP 48SX/48GX are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project and does not bundle proprietary HP ROM images.*

**XWay48** is a native **Wayland** and **Multi-OS** HP 48SX / HP 48GX Saturn calculator emulator engineered with a strict **Deep 3-Zone / 4-Contract ISO C11 Hardware Abstraction Layer (`MOC-0.0.1-HAL-001`)**. It runs natively across **7 target platforms**:
- **Linux Wayland:** KDE Plasma 6 (`KWin`), GNOME Shell (`Mutter`), `Labwc` (`wlroots`) — zero `libX11` / `libXext` direct linkage.
- **FreeBSD 14.x / 15.x & GhostBSD Wayland:** `KWin`, `Mutter`, `Labwc` — native OSS `/dev/dsp`, zero `/proc`/`/sys`.
- **Windows `7 ⟷ 11+` (`x64`):** 100% self-contained **Zero-DLL static PE32+ monolith** (`xway48.exe`) + 64-bit NSIS installer, cross-compiled on Linux.

---

## ✨ Key Features (`v0.0.3`)

- **Authentic 49-Button HP 48SX & HP 48GX Vector Faceplate:** Sculpted 3D keycaps, PangoCairo full Unicode typography (`▲ ▼ ◀ ▶ ← ↰ ↱ √ − → ∂ ∫ Σ π ∠ ↵`), `CAIRO_FILTER_NEAREST` `131×64` LCD + 6 XBM annunciators, exact inverse hit-testing across any window size and fractional HiDPI scale (`100%`–`200%`).
- **200 Hz Sleep-Controlled PI-DPLL & Exact Real-Time Clock:** Hardware-accurate Saturn pacing (`View → Throttle CPU`) with **0.0 s drift** against host wall clock (`-40 SF` to display the clock) and ~0% idle CPU in `SHUTDN`.
- **First-Run ROM Setup Wizard & Switch ROM:** Built-in library (`<data_dir>/roms/`) offering one-click download & auto-install of official `gxrom-r.zip` / `sxrom-j.zip` from `hpcalc.org` (using native in-process `WinHTTP` + `zlib` on Windows, `fetch`/`curl` on FreeBSD/Linux) or local `.rom`/`.zip` import + Drag & Drop, plus `File → Switch ROM ▸`.
- **100% Read-Only Legacy `~/.hp48/` Migration & `0.6.4` State Compatibility:** Copies classic `x48` state files into `~/.local/share/xway48/` (`%LOCALAPPDATA%\xway48\` on Windows) without ever modifying `~/.hp48/`.
- **Desktop Integration:** `Gtk.Application` + `GLib.Menu` Global Menu (`File | Edit | View | Help`), live Frameless Mode (including official Wayland `gdk_wayland_window_announce_csd/ssd()`), bezel drag-to-move, right-click LCD frameless toggle, Smart Hybrid keyboard (PC `Shift` stays pure), clipboard Level 1 copy/paste, and lock-free SPSC audio beeper (PipeWire/PulseAudio, OSS, WinMM).

---

## 📦 Prebuilt Deliverables & Installation

See [`build/README.md`](build/README.md) and [`builders/README.md`](builders/README.md) for full details.

| Operating System | Deliverables (`build/`) | Firewall Verification |
| :--- | :--- | :--- |
| **Linux (`x86_64`)** | `build/linux/xway48`, `xway48_0.0.3_amd64.deb`, `xway48-0.0.3-1.x86_64.rpm` | Gates 1–5 **GREEN** (`0` `libX11`/`libXext`) |
| **FreeBSD 14/15 (`amd64`)** | `build/bsd/xway48`, `xway48-0.0.3.pkg` | Gates 1–5 **GREEN** (`0` `libX11`, `0` `/proc`/`/sys`) |
| **Windows `7 ⟷ 11+` (`x64`)** | `build/windows/xway48.exe`, `XWay48-0.0.3-Setup.exe` | Gates 1–4 + Gate 6 **Zero-DLL GREEN** |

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
- **ISA-88 Qualification & Bug Register:**
  - [`FAT/2026-11-28 FAT 0.0.3.txt`](FAT/2026-11-28%20FAT%200.0.3.txt) (7-Platform FAT Protocol — `140` tests)
  - [`FAT/XWAY48_LIFETIME_BUG_REGISTER.md`](FAT/XWAY48_LIFETIME_BUG_REGISTER.md)

---

## 🔐 Code Signing Policy

Free open-source code signing for official Windows releases is planned via [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org). Official signed binaries will be built reproducibly from this public repository via GitHub Actions; no private signing keys are ever stored in source control.
