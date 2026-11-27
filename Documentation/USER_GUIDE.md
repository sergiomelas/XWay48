# XWay48 User Guide & Reference Manual

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Release Version:** `v0.1.0` *(Design-Before-Build Documentation Baseline — Native Wayland HP 48 SX/GX Emulator)*  
> **Upstream Heritage:** Based on classic `x48` by Eddie C. Dost and G. Allen Morris III (GPL).  
> *Trademark Notice: HP and HP 48SX/48GX are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project.*

Welcome to **XWay48**, a clean native **Wayland** port of the classic **x48** HP 48SX / HP 48GX Saturn calculator emulator, engineered with a strict 3-Zone Hardware Abstraction Layer (HAL) to run natively across **KDE Plasma 6 (KWin)**, **GNOME Shell (Mutter)**, and **Labwc (wlroots)** with full HiDPI / fractional scaling support.

---

## Table of Contents
1. [Introduction & Supported Models](#1-introduction--supported-models)
2. [ROM Setup & First Launch](#2-rom-setup--first-launch)
3. [Storage Paths & Non-Destructive `~/.hp48` Migration](#3-storage-paths--non-destructive-hp48-migration)
4. [Command-Line Options](#4-command-line-options)
5. [Keyboard Shortcuts Reference](#5-keyboard-shortcuts-reference)
6. [Building from Source (Linux Wayland)](#6-building-from-source-linux-wayland)
7. [Troubleshooting & FAQ](#7-troubleshooting--faq)

---

## 1. Introduction & Supported Models

- **Supported Calculator Hardware:** HP 48S, HP 48SX (32 KB RAM + Ports 1 & 2), HP 48G, HP 48GX (128 KB RAM + bank-switched Ports 1 & 2).
- **Native Wayland Rendering:** Built on **GTK3 + Cairo** running directly on Wayland (zero X11/XWayland dependency).
- **HiDPI Ready:** Razor-sharp 131×64 LCD pixel scaling and clean SX/GX faceplate rendering at `1x`, `1.25x`, `1.5x`, and `2x` display scales.

---

## 2. ROM Setup & First Launch

XWay48 does not ship proprietary HP ROM images. Provide your own legally obtained HP 48SX or HP 48GX ROM dump:

```bash
# First launch with a ROM image
xway48 --initialize --rom /path/to/gxrom-r
```

Subsequent launches automatically resume your saved calculator state (RAM, stack, flags, and ports):

```bash
xway48
```

---

## 3. Storage Paths & Non-Destructive `~/.hp48` Migration

XWay48 follows the XDG Base Directory specification:
- **Calculator State & ROM:** `~/.local/share/xway48/` (`rom`, `hp48`, `ram`, `port1`, `port2`)
- **Preferences:** `~/.config/xway48/xway48.ini`

**Legacy `~/.hp48/` Compatibility:** If you already use classic `x48`, XWay48 performs a **100% read-only copy** from `~/.hp48/` into `~/.local/share/xway48/` on first run. Your original `~/.hp48/` directory is never modified or deleted.

---

## 4. Command-Line Options

| Option | Description |
| :--- | :--- |
| `--rom <file>` | Path to HP 48SX / HP 48GX ROM image |
| `--home <dir>` | Override state directory (default: `~/.local/share/xway48`) |
| `--initialize` | Initialize a fresh calculator state from the specified ROM |
| `--reset` | Perform a warm reset on startup |
| `--serial` / `--line <dev>` | Enable serial connection on a specific device |
| `--terminal` | Enable Unix98 PTY wire serial link |
| `--throttle` | Pace emulation speed closer to real HP 48 hardware |
| `--debug` | Enable interactive CLI Saturn debugger |
| `--verbose` / `--quiet` | Adjust diagnostic logging |
| `--version` / `--help` | Display version or usage summary |

---

## 5. Keyboard Shortcuts Reference

| PC Key | HP 48 Key |
| :--- | :--- |
| `0`–`9`, `.` | Digits & decimal point |
| `+`, `-`, `*`, `/` | Arithmetic operators |
| `Enter` / `Return` | `ENTER` |
| `BackSpace` | `<-` (Backspace / Drop) |
| `Delete` | `DEL` |
| `Escape` | `ON` / `CANCEL` |
| `Arrow Keys` | Up / Down / Left / Right cursor keys |
| `F1`–`F6` | Soft menu keys `A`–`F` |
| `a`–`z` / `A`–`Z` | Alpha keys |

*(Full faceplate mouse controls, clipboard copy/paste, and Drag-and-Drop object loading will be documented here as Milestones M2–M3 land.)*

---

## 6. Building from Source (Linux Wayland)

```bash
meson setup build
ninja -C build
./build/xway48 --help
```

---

## 7. Troubleshooting & FAQ

- **Verify native Wayland mode:** Run with `WAYLAND_DISPLAY` active; `ldd build/xway48` should show zero `libX11` linkage.
- **Stuck key after Alt+Tab:** XWay48 automatically releases all held calculator keys on window focus-out.
