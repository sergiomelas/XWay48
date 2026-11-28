# XWay48 User Guide & Reference Manual

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Release Version:** `v0.0.3` (`M3 Bring-Up` — Native Wayland & Multi-OS HP 48SX/48GX Emulator)  
> **Supported Platforms (7):** Linux (`KWin`, `Mutter`, `Labwc`), FreeBSD 14.x/15.x & GhostBSD (`KWin`, `Mutter`, `Labwc`), Windows (`7 ⟷ 11+` Zero-DLL)  
> **Upstream Heritage:** Based on classic `x48` by Eddie C. Dost and G. Allen Morris III (GPL).  
> *Trademark Notice: HP and HP 48SX/48GX are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project.*

---

## Table of Contents
1. [Supported Models & First-Run ROM Setup Wizard](#1-supported-models--first-run-rom-setup-wizard)
2. [Switching ROMs, Reset & Storage Paths](#2-switching-roms-reset--storage-paths)
3. [Global Menu, Frameless Mode & Window Controls](#3-global-menu-frameless-mode--window-controls)
4. [Real-Time Clock (`-40 SF`) & 200 Hz PI-DPLL Throttle](#4-real-time-clock--40-sf--200-hz-pi-dpll-throttle)
5. [Smart Hybrid Keyboard Shortcuts Reference](#5-smart-hybrid-keyboard-shortcuts-reference)
6. [Command-Line Options](#6-command-line-options)
7. [Building from Source](#7-building-from-source)

---

## 1. Supported Models & First-Run ROM Setup Wizard

XWay48 emulates both the **HP 48S / 48SX** (32 KB RAM + Ports 1 & 2) and **HP 48G / 48GX** (128 KB RAM + bank-switched Ports 1 & 2). Proprietary HP ROMs are not bundled in any package.

On first launch (when no ROM exists in `<data_dir>/roms/` and no legacy `~/.hp48/` state is present), the **HP 48 ROM Setup Wizard** offers two choices:
1. **Download from hpcalc.org…** — downloads and auto-installs official `gxrom-r.zip` (HP 48GX Rev R) and/or `sxrom-j.zip` (HP 48SX Rev J) into `<data_dir>/roms/`.
2. **Import Local File…** — imports an existing `.rom`, raw ROM image (`sxrom-j` / `gxrom-r`), or `.zip` archive from your computer. You can also **Drag & Drop** a `.rom` or `.zip` file directly onto the calculator window.

---

## 2. Switching ROMs, Reset & Storage Paths

- **Switch ROM:** Open **`File → Switch ROM ▸`** to switch between any installed HP 48SX / HP 48GX ROMs, download more from `hpcalc.org`, or import a local file.
- **Reset:** `File → Warm Reset` restarts the Saturn CPU preserving RAM; `File → Cold Reset (Initialize Memory)` clears RAM to a fresh boot.
- **Canonical Storage Directories:**
  - **Linux / FreeBSD:** State & ROMs in `~/.local/share/xway48/` (`roms/`, `rom`, `hp48`, `ram`, `port1`, `port2`); UI settings in `~/.config/xway48/settings.ini`.
  - **Windows:** State, ROMs & `settings.ini` in `%LOCALAPPDATA%\xway48\`.
- **100% Read-Only Legacy `~/.hp48/` Migration:** On first run, if classic `x48` files exist in `~/.hp48/`, XWay48 performs a strictly read-only copy without ever modifying or deleting `~/.hp48/`. Saved states remain 100% wire-compatible with classic `x48` (`0.6.4` format).

---

## 3. Global Menu, Frameless Mode & Window Controls

- **Menus:** `File` (Save State, Switch ROM, Warm/Cold Reset, Open State Folder, Quit), `Edit` (Copy Stack Level 1, Paste Numbers), `View` (Frameless Mode, Throttle CPU, Mute Beeper, Serial/Wire PTY Info), `Help` (Keyboard Shortcuts, 3-Tab About XWay48).
- **Frameless Mode:** Toggle via **`View → Frameless Mode`** or by **right-clicking anywhere on the LCD screen**. Drag any non-button bezel area to move the window.
- **Resize & HiDPI:** Drag any corner/edge for smooth 1:2 aspect-ratio scaling (`CAIRO_FILTER_NEAREST` LCD + PangoCairo vector legends).

---

## 4. Real-Time Clock (`-40 SF`) & 200 Hz PI-DPLL Throttle

- **Enable the HP 48 Real-Time Clock on the LCD:** Press `4`, `0`, `+/-`, `ENTER`, then press `α` twice, type `S` (`SIN`) `F` (6th white softkey), and press `ENTER`. The clock stays locked to host wall time (`0.0 s` drift).
- **Speed Control:** **`View → Throttle CPU (Real Hardware PLL)`** toggles between real hardware speed (200 Hz PI-DPLL, enabled by default) and unthrottled maximum speed.

---

## 5. Smart Hybrid Keyboard Shortcuts Reference

PC `Shift` stays a **pure PC modifier** so shifted symbols (`+`, `*`, `(`, `)`, `'`) work on all international layouts.

| PC Key | HP 48 Key / Action |
| :--- | :--- |
| `0`–`9`, `.`, `+`, `-`, `*`, `/` | Digits, decimal point & arithmetic operators |
| `Enter` / `Return` | `ENTER` |
| `BackSpace` / `Delete` | `←` (BS/DROP) and `DEL` |
| `Escape` | `ON` / `CANCEL` |
| `F1`–`F6` | Soft menu keys `A`–`F` |
| `Arrow Keys` | Cursor `▲ ▼ ◀ ▶` |
| `Tab` | `NXT` |
| `[` or `Left Ctrl` | Left-Shift (`◀` Orange / Purple) |
| `]` or `Right Ctrl` | Right-Shift (`▶` Blue / Green) |
| `Alt` | Alpha (`α`), then `A`–`Z` |
| `Right-Click LCD` | Toggle Frameless Mode |
| `Ctrl+Shift+Q` | Save state & quit |

---

## 6. Command-Line Options

| Option | Description |
| :--- | :--- |
| `--rom <file>` | Path to HP 48SX / HP 48GX ROM image |
| `--home <dir>` | Override state directory |
| `--initialize` | Initialize a fresh calculator state from the specified ROM |
| `--reset` | Perform a warm reset on startup |
| `--serial` / `--line <dev>` | Enable serial connection on a specific device |
| `--terminal` | Enable Unix98 PTY wire serial link (Linux/FreeBSD) |
| `--throttle` | Enable 200 Hz PI-DPLL real-hardware pacing |
| `--debug` | Enable interactive CLI Saturn debugger |
| `--verbose` / `--quiet` | Adjust diagnostic logging |
| `--version` / `--help` | Display version or usage summary |

---

## 7. Building from Source

See [`builders/README.md`](../builders/README.md) for the canonical non-interactive scripts across Linux (`BuildDeb.sh`, `BuildRpm.sh`), FreeBSD (`BuildPkg.sh`), and Windows (`BuildNsis.sh`).
