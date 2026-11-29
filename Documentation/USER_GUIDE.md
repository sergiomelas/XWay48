# XWay48 User Guide and Emulated HP 48SX / HP 48GX ROM Reference

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Release Version:** `v0.1.0` (`Beta 1` — Native Wayland & Multi-OS Saturn Emulator)  
> **Supported Platforms (7):** Linux (`KWin`, `Mutter`, `Labwc`), FreeBSD 14.x/15.x & GhostBSD (`KWin`, `Mutter`, `Labwc`), Windows (`7 ⟷ 11+` Zero-DLL)  
> **Upstream Heritage:** Modernized from classic `x48` (`0.6.4`) by Eddie C. Dost and G. Allen Morris III (GPL).  
> **Scope, Copyright & Trademark Notice:** This document is the official user manual of the **XWay48 software emulator**. It explains how to configure and operate XWay48 and describes the capabilities exposed by user-supplied **HP 48SX** and **HP 48GX** ROM images running inside the emulator. All prose, examples, diagrams, and reference tables are independently and originally authored for XWay48. *HP*, *Hewlett-Packard*, *HP 48SX*, and *HP 48GX* are trademarks of HP Inc. XWay48 is an independent, non-commercial open-source project and does not distribute proprietary ROM images.  
> **Visual Examples & Headless Capture Notice:** Every LCD figure under `Documentation/User Guide Generated Pictures/` is an original screen capture generated programmatically by running XWay48's open-source Saturn emulation core (`libx48core`) in headless mode against user-supplied ROM images — zero scans, illustrations, or graphic assets are reproduced from any HP manual.

![XWay48 Beta 1 Release Banner](../Beta%20Release%20Pic%20-%20github.png)

---

## Table of Contents

### Part 1 — XWay48 Multi-OS Emulator
1. [Installation and First Launch](#1-installation-and-first-launch)
2. [ROM Management, Per-ROM RAM Slots and Storage Paths](#2-rom-management-per-rom-ram-slots-and-storage-paths)
3. [Global Menu, Clipboard Paste, Preferences, Localization and Display](#3-global-menu-clipboard-paste-preferences-localization-and-display)
4. [Host Keyboard Mapping and Hardware Combos](#4-host-keyboard-mapping-and-hardware-combos)
5. [CLI Utilities, Expansion Cards, ROM Dumping and Debugger](#5-cli-utilities-expansion-cards-rom-dumping-and-debugger)

### Part 2 — Common Emulated ROM Guide: HP 48SX and HP 48GX
6. [Your First 10 Minutes in XWay48: RPN for Complete Beginners](#6-your-first-10-minutes-in-xway48-rpn-for-complete-beginners)
7. [Emulated LCD Layout, Annunciators, Key Planes and Menus](#7-emulated-lcd-layout-annunciators-key-planes-and-menus)
8. [The RPN Stack, Command Line and Object Editor](#8-the-rpn-stack-command-line-and-object-editor)
9. [Object Types and Emulated Memory Architecture](#9-object-types-and-emulated-memory-architecture)
10. [Variables, Directories and Algebraic Evaluation](#10-variables-directories-and-algebraic-evaluation)
11. [Common Math Functions and User-Defined Functions](#11-common-math-functions-and-user-defined-functions)
12. [Complex Numbers and 2D and 3D Vectors](#12-complex-numbers-and-2d-and-3d-vectors)
13. [Unit Management and Dimensional Analysis](#13-unit-management-and-dimensional-analysis)
14. [Binary Integers and Bitwise Arithmetic](#14-binary-integers-and-bitwise-arithmetic)
15. [Customizing Menus and the User Keyboard](#15-customizing-menus-and-the-user-keyboard)
16. [The 2D EquationWriter](#16-the-2d-equationwriter)
17. [HP Solve Numerical Root Finder](#17-hp-solve-numerical-root-finder)
18. [2D Graphics, Plotting and Function Analysis](#18-2d-graphics-plotting-and-function-analysis)
19. [Matrices, MatrixWriter and Linear Algebra](#19-matrices-matrixwriter-and-linear-algebra)
20. [Statistics, Regression and Probability Distributions](#20-statistics-regression-and-probability-distributions)
21. [Symbolic Algebra and Calculus](#21-symbolic-algebra-and-calculus)
22. [Emulated Real-Time Clock, Alarms and Date and Time Arithmetic](#22-emulated-real-time-clock-alarms-and-date-and-time-arithmetic)
23. [User RPL Programming: Fundamentals, Control Flow, UI and Errors](#23-user-rpl-programming-fundamentals-control-flow-ui-and-errors)
24. [Original User RPL Engineering Cookbook](#24-original-user-rpl-engineering-cookbook)
25. [Virtual Serial and IR IO, Emulated Printing and Virtual Expansion Cards](#25-virtual-serial-and-ir-io-emulated-printing-and-virtual-expansion-cards)

### Part 3 — Emulated HP 48SX ROM Specifics
26. [HP 48SX ROM Profile, Classic Softkey Workflows and Virtual Flat Ports](#26-hp-48sx-rom-profile-classic-softkey-workflows-and-virtual-flat-ports)

### Part 4 — Emulated HP 48GX ROM Specifics
27. [HP 48GX ROM Profile, Input Forms, 3D Graphics, Equation Library, Advanced Math and Virtual Banked Port 2](#27-hp-48gx-rom-profile-input-forms-3d-graphics-equation-library-advanced-math-and-virtual-banked-port-2)

### Part 5 — Reference Appendices
28. [Appendix A: Emulated HP 48SX vs HP 48GX ROM Comparison Matrix](#28-appendix-a-emulated-hp-48sx-vs-hp-48gx-rom-comparison-matrix)
29. [Appendix B: Essential System Flags Reference](#29-appendix-b-essential-system-flags-reference)
30. [Appendix C: Built-In Menu Numbers, Emulated Diagnostics and Common Errors](#30-appendix-c-built-in-menu-numbers-emulated-diagnostics-and-common-errors)
31. [Appendix D: Complete HP 48SX and HP 48GX Command Dictionary](#31-appendix-d-complete-hp-48sx-and-hp-48gx-command-dictionary)

---

# Part 1 — XWay48 Multi-OS Emulator

## 1. Installation and First Launch

XWay48 is a native Wayland and multi-OS emulator of both the **HP 48S / 48SX** (256 KB ROM, 32 KB base RAM, Ports 1 & 2) and the **HP 48G / 48GX** (512 KB ROM, 128 KB base RAM, bank-switched Ports 1 & 2). It runs on a strict 3-Zone ISO C11 Hardware Abstraction Layer (HAL) with zero X11 linkage on Linux/FreeBSD and zero external DLLs on Windows.

### Native Packages

- **Debian / Ubuntu / Linux Mint (`.deb`):**
  ```bash
  sudo dpkg -i build/linux/xway48_<ver>_amd64.deb
  ```
- **Fedora / openSUSE / RHEL (`.rpm`):**
  ```bash
  sudo dnf install build/linux/xway48-<ver>-1.x86_64.rpm
  ```
- **FreeBSD 14.x / 15.x and GhostBSD (`.pkg`):**
  ```sh
  sudo pkg add -f build/bsd/xway48-<ver>.pkg
  ```
- **Windows `7 ⟷ 11+` (`x64` Zero-DLL):**
  - Run `build/windows/XWay48-<ver>-Setup.exe` for Start Menu and desktop integration, **or**
  - Launch standalone portable `build/windows/xway48.exe` directly from any folder — no Visual C++ Redistributable or GTK runtime DLLs are required.

### First-Run ROM Setup Wizard

XWay48 never bundles proprietary ROM images. On first start — when no ROM exists in `<data_dir>/roms/` and no legacy `~/.hp48/` state is detected — the **HP 48 ROM Setup Wizard** opens automatically:

1. **Download from `hpcalc.org`…** — downloads and extracts official `gxrom-r.zip` (HP 48GX Rev R) and/or `sxrom-j.zip` (HP 48SX Rev J) directly in-process into `<data_dir>/roms/`.
2. **Import Local File…** — imports an existing `.rom`, raw ROM image (`sxrom-j`, `gxrom-r`), or `.zip` archive from disk.
3. **Drag and Drop** — at any time, drop any `.rom` or `.zip` file directly onto the calculator window to import and boot it.

> **First Cold Boot Prompt:** When initializing a fresh ROM image, the HP 48 displays `Try to recover memory?`. Press **`F`** (`F6` or the rightmost white softkey — `NO`) to complete clean memory initialization (`Memory Clear`).

---

## 2. ROM Management, Per-ROM RAM Slots and Storage Paths

```mermaid
flowchart LR
    UI["XWay48 Frontend (Zone 3A)"] --> SW["File -> Switch ROM"]
    SW --> S1["Slot: states/sx-hash/ (hp48, ram, port1, port2)"]
    SW --> S2["Slot: states/gx-hash/ (hp48, ram, port1, port2)"]
    S1 --> ACT["Active State Dir (rom, hp48, ram)"]
    S2 --> ACT
    ACT --> CORE["Saturn CPU Core (Zone 1)"]
```

### Cross-ROM Persistent RAM Slots
Open **`File → Switch ROM ▸`** to switch between any installed HP 48SX and HP 48GX ROMs, download additional ROMs from `hpcalc.org`, or import a local file. Each ROM is fingerprinted with a 64-bit content hash and assigned its own isolated RAM slot under `<data_dir>/states/<sx|gx>-<hash>/`. Switching from an HP 48SX session to an HP 48GX session and back preserves each calculator's stack, variables, directories, and flags independently and automatically resynchronizes the internal clock with host wall time.

### Persistence Policies and Reset Controls
- **RAM Persistence (`File → Preferences…`):** Configure independently how **On ROM switch** and **On exit** behave:
  - **Save automatically** (default — zero confirmation popups)
  - **Ask every time** (prompts Save / Discard / Cancel)
  - **Discard unsaved changes** (restores the last explicitly saved snapshot)
- **Manual Snapshot:** Choose **`File → Save State`** at any moment to flush RAM and CPU registers immediately to disk.
- **Warm Reset (`File → Warm Reset`):** Restarts the Saturn CPU (`ON+C`) while keeping user RAM intact.
- **Cold Reset (`File → Cold Reset`):** Wipes user RAM to a fresh factory boot (same as `--initialize`).
- **Single-Instance Protection:** Launching a second `xway48` instance focuses the running window and exits cleanly without touching active `ram`/`hp48` files (`--help` and `--version` remain usable while an instance is running).

### Canonical Storage Directories

| Platform | ROMs, Active State & Per-ROM Slots | UI Settings (`settings.ini`) |
| :--- | :--- | :--- |
| **Linux / FreeBSD** | `~/.local/share/xway48/` (`roms/`, `states/`, `rom`, `hp48`, `ram`, `port1`, `port2`) | `~/.config/xway48/settings.ini` |
| **Windows (`7 ⟷ 11+`)** | `%LOCALAPPDATA%\xway48\` (`roms/`, `states/`, `rom`, `hp48`, `ram`, `port1`, `port2`) | `%LOCALAPPDATA%\xway48\settings.ini` |

### Read-Only Legacy `~/.hp48/` Migration
If classic `x48` files exist in `~/.hp48/` (`%USERPROFILE%\.hp48\` on Windows) on first run, XWay48 copies them strictly read-only into its own directory without modifying or deleting `~/.hp48/`. Saved states remain 100% binary-compatible with classic `x48` format `0.6.4`.

---

## 3. Global Menu, Clipboard Paste, Preferences, Localization and Display

### Streamlined Global Menu (`File | Edit | Help`)
- **`File`:** `Save State`, `Switch ROM ▸`, `Warm Reset`, `Cold Reset (Initialize Memory)`, **`Preferences…`**, `Open State Folder`, `Quit`.
- **`Edit`:** `Copy Stack Level 1` (copies Level 1 to host clipboard), `Paste Numbers` (injects numeric clipboard contents onto the stack), `Paste String / Command` (injects formulas, commands, or full User RPL programs into the command line).
- **`Help`:** `User Guide…` (opens this embedded multilingual handbook), `Keyboard Shortcuts…`, `Report a Bug Online...` (opens the GitHub Issues tracker in your browser), `About XWay48` (`About | Credits | License` 3-tab dialog).

### Clipboard Copy, Paste Numbers & Paste String / Command
XWay48 provides deterministic, zero-timer hardware clipboard injection driven directly by the Saturn keyboard matrix (`KEYSTATE`/`KEYBUFFER` handshake). During injection, XWay48 temporarily accelerates the CPU and mutes key clicks so even long User RPL programs load in under half a second, then automatically restores your previous CPU throttle and audio mute settings.

- **`Edit → Copy Stack Level 1`:** Copies the object currently on Stack Level 1 directly to your host clipboard.
- **`Edit → Paste Numbers`:** Best for numeric data — handles positive and negative values (`-123.45`), scientific notation (`1.5e-3`, `6.022E23`), space-separated values, and multi-line lists (each newline presses `ENTER` to push the value onto the stack).
- **`Edit → Paste String / Command`:** Injects algebraic expressions, HP 48 commands, and complete **User RPL programs** directly into the calculator's edit line.
  - **Try Examples Directly from This User Guide:** Highlight any formula, command sequence, or RPL program block in the chapters and Cookbook below, press `Ctrl+C` (or right-click → **Copy**), switch to XWay48, and choose **`Edit → Paste String / Command`**. Review the code on the LCD, then press **`Enter`** (`ENTER`) to push or compile the program onto Stack Level 1 — from there you can press **`EVAL`** (`O` in normal mode / `EVAL` key) to run it immediately, or type `'MYPROG' STO` to save it into your `VAR` menu.
  - **Automatic Notation Translation:** Paste String automatically translates all three common HP 48 text notations outside `"..."` string literals:
    - **Unicode:** `« ... »`, `→`, `π`, `√`, `∂`, `−`, `×`, `÷`
    - **Full ASCII:** `<< ... >>`, `->`
    - **Classic HP 48 / Kermit ASCII:** `\<< ... \>>`, `\->`
  - **Literal Strings Preserved:** Characters inside double quotes `"..."` are kept literal so text banners and prompts paste faithfully.
  - **Uninterrupted Transfer:** Accidental keypresses during injection are ignored so your paste completes cleanly without truncation.

### Compact Single-Card `File → Preferences…` Dialog
All runtime settings are consolidated into one compact desktop dialog:
1. **State & RAM Persistence:** `On ROM switch` and `On exit` policies (`Save automatically` / `Ask every time` / `Discard unsaved changes`).
2. **Display, CPU & Audio:**
   - **Frameless mode:** hides titlebar/menubar (also toggleable live by **right-clicking anywhere on the LCD**; drag any non-button bezel area to move the window).
   - **Throttle CPU (500 Hz real hardware PLL):** paces the Saturn CPU with a monotonic 500 Hz PI-DPLL (`x48_hal_monotonic_ns` / `x48_hal_sleep_ns`) matching authentic HP 48SX/GX timing. Uncheck for full-speed unthrottled computation during heavy numerical integration or 3D surface plotting.
   - **Mute beeper audio:** silences the synthesized piezoelectric speaker (`BEEP` and error tones).
3. **Serial / Wire I/O:** Displays selectable monospace paths for the active **Wire PTY** (e.g., `/dev/pts/4`) and **IR Device**.

### Display Scaling and Monolithic Localization
- **HiDPI Vector Faceplate:** Drag any window edge/corner for smooth locked 1:2 aspect scaling. The 131×64 LCD renders pixel-sharp (`CAIRO_FILTER_NEAREST`) while faceplate labels use PangoCairo vector typography at `100%`, `125%`, `150%`, and `200%` display scales.
- **9-Language Monolithic Localization:** All UI translations are embedded directly in the single executable via GLib `GResource` (zero external `/usr/share/locale` files): **English**, **Italiano**, **Español**, **Français**, **Català**, **Deutsch**, **Українська**, **Русский**, and **简体中文**.

---

## 4. Host Keyboard Mapping and Hardware Combos

XWay48 uses a **Smart Hybrid Keyboard** design: PC `Shift` stays a pure PC modifier so shifted characters (`+`, `*`, `(`, `)`, `'`, `"`) work accurately across US, Italian, German, French, Spanish, and other international layouts. Held keys release automatically on window focus-out (`Alt+Tab`).

| PC Key / Gesture | HP 48 Key / Action |
| :--- | :--- |
| `0`–`9`, `.`, `+`, `-`, `*`, `/` | Digits, decimal point, and four basic operators |
| `Enter` / `Return` | `ENTER` |
| `BackSpace` / `Delete` | `←` (Backspace / `DROP`) and `DEL` |
| `Escape` | `ON` / `CANCEL` (`ATTN`) |
| `F1` – `F6` | Soft menu keys `A` – `F` |
| `Arrow Keys` | Cursor keys `▲`, `▼`, `◀`, `▶` |
| `Tab` | `NXT` (next menu page) |
| `[` or `Left Ctrl` | Left-Shift (`◀` Orange on SX / Purple on GX) |
| `]` or `Right Ctrl` | Right-Shift (`▶` Blue on SX / Green on GX) |
| `Alt` | Alpha (`α`), followed by `A`–`Z` |
| `Right-Click on LCD` | Toggle Frameless Mode |
| `Ctrl+Shift+Q` | Save state (per policy) and quit |

### Multi-Key Hardware Combos
- **LCD Contrast (`ON + +` / `ON + -`):** Hold `Escape`, press `+` (darker) or `-` (lighter) through hardware levels `0..31`.
- **Power Off (`Right-Shift + ON`):** Press `]` (or Right-Ctrl) then `Escape`. The LCD blanks cleanly and the Saturn CPU enters `SHUTDN` idle (~0% host CPU). Press `Escape` (`ON`) to wake instantaneously.
- **ROM Self-Test (`ON + E`):** Hold `Escape`, press `F5`, release both → runs internal ROM CRC check (`IROM OK`).
- **Warm Reset (`ON + C`):** Hold `Escape`, press `F3`, release both (same as `File → Warm Reset`).
- **Factory Memory Wipe (`ON + A + F`):** Hold `Escape`, hold `F1`, press `F6`, release all (same as `File → Cold Reset`).

---

## 5. CLI Utilities, Expansion Cards, ROM Dumping and Debugger

Packaged Linux and FreeBSD builds install namespaced companion tools (`xway48-mkcard`, `xway48-dump2rom`, `xway48-checkrom`) with zero conflict against classic `x48`.

### Command-Line Options

| Flag | Purpose |
| :--- | :--- |
| `--rom <file>` | Boot a specific HP 48SX / HP 48GX ROM image |
| `--home <dir>` | Override the active state/data directory |
| `--initialize` | Cold-initialize fresh RAM from the selected ROM |
| `--reset` | Trigger a warm reset immediately upon launch |
| `--serial` / `--line <dev>` | Attach the wire serial UART to a host device |
| `--terminal` | Allocate a Unix98 PTY wire link (Linux & FreeBSD) |
| `--throttle` | Enable 200 Hz real-hardware PI-DPLL pacing |
| `--debug` | Open the interactive CLI Saturn CPU debugger (`reset`/`cont`/`exit`) |
| `--verbose` / `--quiet` | Increase or suppress diagnostic output |
| `--version` / `--help` | Print build version or CLI usage and exit |

### Creating RAM and ROM Cards (`xway48-mkcard`)
```bash
# Create a 128 KB RAM card image in Port 1 (Linux / FreeBSD):
xway48-mkcard 128k ~/.local/share/xway48/port1
```
On Windows, place the file at `%LOCALAPPDATA%\xway48\port1` (or `port2`). To attach a read-only application ROM card (such as the HP 82211A Equation Library card on HP 48SX), copy the card image to `port1`/`port2` and make it read-only (`chmod 444`). XWay48 automatically detects read-only card files as ROM cards.

### Dumping and Verifying a Physical HP 48 ROM
1. Transfer `romdump/ROMDump` from this repository to your physical HP 48 via Kermit (`9600` baud, binary).
2. In Kermit on your PC, run `log session` and `connect`.
3. On your physical HP 48, run `#0h #7FFF0h ROMDump` (48S/SX, ~15 min) or `#0h #FFFF0h ROMDump` (48G/GX, ~30 min), then close `session.log`.
4. Convert and verify the dump:
   ```bash
   xway48-dump2rom session.log      # generates rom.dump
   xway48-checkrom rom.dump         # verifies ROM version & CRC
   ```
5. Import `rom.dump` via **`File → Switch ROM → Import Local File…`** or drag & drop it onto the XWay48 window.

### Troubleshooting and Building from Source
- **Confirm Zero-X11 Native Wayland Mode (Linux/FreeBSD):** Run `readelf -d build/linux/xway48` — zero `libX11` or `libXext` dependencies appear.
- **Reset to First-Run Wizard:** Delete `~/.local/share/xway48` (Linux/FreeBSD) or `%LOCALAPPDATA%\xway48` (Windows) and relaunch.
- **Build from Source:** Use the canonical sequential builder scripts in [`builders/README.md`](../builders/README.md) (`BuildDeb.sh`, `BuildRpm.sh`, `BuildPkg.sh`, `BuildNsis.sh`). Never run builders for different OS targets concurrently.

---

# Part 2 — Common Emulated ROM Guide: HP 48SX and HP 48GX

Everything in **Part 2** describes functionality provided identically by **both HP 48SX and HP 48GX ROM images** when running inside XWay48. ROM-specific differences and exclusive subsystems are documented separately in [Part 3 (HP 48SX ROM)](#26-hp-48sx-rom-profile-classic-softkey-workflows-and-virtual-flat-ports) and [Part 4 (HP 48GX ROM)](#27-hp-48gx-rom-profile-input-forms-3d-graphics-equation-library-advanced-math-and-virtual-banked-port-2).

## 6. Your First 10 Minutes in XWay48: RPN for Complete Beginners

If you have **never used an HP 48 or an RPN (Reverse Polish Notation) calculator before**, start right here! You will notice immediately that there is **no `=` key** on the faceplate — instead, there is a big **`ENTER`** key. That single design decision makes the HP 48 faster, less error-prone, and far more powerful than an ordinary algebraic calculator.

### The Core Idea in 30 Seconds
Imagine a stack of trays on a desk. Whenever you type a number and press **`ENTER`**, you place it on the bottom tray (**Level 1**), pushing earlier numbers up to **Level 2**, **Level 3**, **Level 4**, and so on. Whenever you press an operator (`+`, `-`, `*`, `/`, `√x`, `SIN`), it grabs the numbers it needs from the bottom of the stack, computes the answer, and drops the result right back onto **Level 1**.

### Hands-On Lesson 1: Basic Arithmetic (`(12 + 8) × (15 - 6) ÷ 5`)
Try typing this right now inside XWay48 (either by clicking keys or using your PC keyboard):

| Step | What You Press | Stack Level 2 | Stack Level 1 | Why It Works |
| :---: | :--- | :---: | :---: | :--- |
| 1 | `12` `[ENTER]` | *(empty)* | `12` | Places `12` on Level 1 |
| 2 | `8` `[+]` | *(empty)* | `20` | Typing `8` and pressing `+` immediately adds `12 + 8` |
| 3 | `15` `[ENTER]` | `20` | `15` | `20` stays safely parked on Level 2! |
| 4 | `6` `[-]` | `20` | `9` | Computes `15 - 6 = 9` right below `20` |
| 5 | `[*]` | *(empty)* | `180` | Multiplies Level 2 (`20`) × Level 1 (`9`) |
| 6 | `5` `[÷]` | *(empty)* | `36` | Divides `180 ÷ 5 = 36` — zero parentheses needed! |

> **Golden Rule for Beginners:** You only press `ENTER` to **separate two numbers** (like `12` and `8`, or `15` and `6`). You do **not** need to press `ENTER` before an operator like `+`, `-`, `*`, `/`, `√x`, or `SIN` — pressing the operator finishes the number you just typed and applies the math in one step!

### Hands-On Lesson 2: Fixing Mistakes Safely
- **Typed a wrong digit?** Press **`←`** (`BackSpace`) to erase digits while typing.
- **Wrong value on Level 1?** Press **`←`** (`BackSpace`) with an empty command line to **`DROP`** Level 1.
- **Divided backwards (`5 ÷ 20` instead of `20 ÷ 5`)?** Before pressing `÷`, press **`▶`** (Right Arrow, `SWAP`) to swap Levels 1 and 2!
- **Pressed the wrong operator by mistake?** Press **`◀ UNDO`** (`Left-Shift + ←`, i.e. `[` then `BackSpace`) — the entire stack jumps straight back to before your mistake!

### Hands-On Lesson 3: Using Scientific Functions and Variables
1. **Compute √(3² + 4²) (hypotenuse):**
   - `3` `[◀ x²]` → `9`
   - `4` `[◀ x²]` → Level 2: `9`, Level 1: `16`
   - `[+]` → `25`
   - `[√x]` → **`5`**
2. **Store a value in a named variable (`R = 470`):**
   - `470` `[ENTER]`
   - Press **`'`** (single quote), press **`α`** (`Alt`), type `R`, press **`ENTER`** → Level 1 shows `'R'`
   - Press **`STO`** → `470` is saved! Now press **`VAR`** and notice the brand-new `[R]` softkey at the bottom of the LCD (`F1`)! Pressing `F1` recalls `470` anytime.
3. **Evaluate a symbolic formula (`'2*π*R'`):**
   - Press `'`, type `2*`, press `◀ π`, type `*R`, press `ENTER` → `'2*π*R'` sits on Level 1.
   - Press **`EVAL`** → `'2*π*470'` (exact symbolic!).
   - Press **`▶ →NUM`** (`Right-Shift + EVAL`) → **`2953.09709437`**!
4. **Draw your very first graph (`SIN(X)/X`):**
   - Push `'SIN(X)/X'` to Level 1, type `STEQ` (`ENTER`), then:
     - **On HP 48SX ROM:** press `◀ PLOT` → `PLOTR` → `ERASE` → `AUTO`!
     - **On HP 48GX ROM:** press `◀ PLOT` → `ERASE` → `DRAW` (or `AUTO`)!
   - Press `ON` (`Escape`) to return cleanly to the stack.

Once those four mini-lessons feel natural — usually in under 10 minutes — you already understand the foundation of the entire HP 48 ecosystem!

| Stage 1: Entering Operands onto the RPN Stack | Stage 2: Computed Results, Stored `[R]` & Live Clock |
| :---: | :---: |
| ![RPN Stack Stage 1 Inputs](User%20Guide%20Generated%20Pictures/ch06_rpn_step1_inputs.png) | ![RPN Stack Stage 2 Results](User%20Guide%20Generated%20Pictures/ch06_rpn_step2_result.png) |
| *Operands `12`, `8`, `15`, `6` stacked cleanly with zero parentheses.* | *`(12+8)×(15-6)÷5 = 36`, `470 Ω ∥ 1000 Ω = 319.7279 Ω`, variable `[R]` in `VAR`, and `-40 SF` clock.* |

---

## 7. Emulated LCD Layout, Annunciators, Key Planes and Menus

XWay48 renders the emulated **131 × 64 pixel** monochrome LCD matrix at exact pixel ratios with four logical areas:

```text
┌────────────────────────────────────────────────────────┐
│ ◀  ▶  α  [alert]  ⌛  ((·))            ← Annunciators  │
│ { HOME ELEC }      RAD  14:32:08       ← Status Area   │
│ 4:                                                     │
│ 3:                          12.5       ← Dynamic Stack │
│ 2:                       3.14159         (Levels 4..1) │
│ 1:                    'SIN(X)/X'                       │
│ [EQN ] [FUNC] [POLR] [PARM] [TRTH] [BAR ] ← Soft Menu  │
└────────────────────────────────────────────────────────┘
```

### Top-Line Annunciators

| Symbol | Emulated ROM State |
| :--- | :--- |
| `◀` | **Left-Shift active** (Orange legends on 48SX faceplate; Purple legends on 48GX faceplate) |
| `▶` | **Right-Shift active** (Blue legends on 48SX faceplate; Green legends on 48GX faceplate) |
| `α` | **Alpha keyboard active** (press once for one character; twice to lock; `α` or `ON` to exit) |
| Alert / Battery icon | Emulated hardware voltage/alert annunciator driven by the ROM (XWay48 always simulates healthy power) |
| Hourglass (`⌛`) | **Busy** — Saturn core is computing, plotting, or running a program (buffers up to 15 keypresses) |
| `((·))` | **I/O Active** (transmitting/receiving over XWay48's virtual UART/IR bridge) or active alarm |

### Status Area Indicators
- **Directory Path:** `{ HOME }` or `{ HOME PROJ RF }`
- **Angle Mode:** `RAD` (radians), `GRAD` (gradians), or blank (`DEG`, degrees)
- **Coordinate Mode:** blank (`RECT`), `∠` (`POLAR`/`CYLIN`), or `∠∠` (`SPHERE`)
- **Base Mode (when non-decimal):** `HEX`, `OCT`, `BIN`
- **Entry & Execution Flags:** `ALG` (algebraic entry), `PRG` (program entry), `1USR` / `USR` (User keyboard), `HALT` (debugger paused), user flags `1..5` if set, and optional **real-time clock** (`-40 SF`).

### Six Keyboard Planes and Delimiter Auto-Pairing
Every key provides up to six layers:
1. **Primary** (label printed on the key face)
2. **Left-Shift (`◀`)** (printed upper-left above key)
3. **Right-Shift (`▶`)** (printed upper-right above key)
4. **Alpha (`α`)** (uppercase `A`–`Z`)
5. **Alpha + Left-Shift (`α ◀`)** (lowercase `a`–`z` and punctuation)
6. **Alpha + Right-Shift (`α ▶`)** (Greek letters `π`, `Σ`, `Δ`, `θ`, math relations `≤`, `≥`, `≠`, `→`, and accented characters)
*(Plus custom bindings in **User Mode (`USR`)**.)*

Opening any delimiter — algebraic `'...'`, string `"..."`, program `« ... »`, list `{ ... }`, array `[ ... ]`, or complex `( ... )` — automatically inserts both opening and closing tokens and places the cursor inside.

### Soft Menu Navigation and Display Formats
- Top-row white keys **`A`–`F`** (`F1`–`F6`) trigger the six tabs at the bottom of the LCD.
- **`NXT`** (`Tab`) advances to the next 6-item page; **`◀ PREV`** returns to the previous page; **`◀ LAST MENU`** / **`▶ MENU`** jumps back to the previous menu.
- A tiny corner bar on the upper-left of a tab indicates a **submenu** or **subdirectory**.

| Format Command | Behavior | Example (`1234.56789`) |
| :--- | :--- | :--- |
| `STD` | Up to 12 significant digits, strips trailing zeros | `1234.56789` |
| `n FIX` | Fixed `n` digits (`0..11`) after the decimal mark | `2 FIX` → `1234.57` |
| `n SCI` | 1 leading digit + `n` fractional digits + power of 10 | `3 SCI` → `1.235E3` |
| `n ENG` | Exponent forced to a multiple of 3 (engineering SI scaling) | `2 ENG` → `1.23E3` |

> Internal floating-point calculations always maintain **12 significant digits** with exponent range `±499` regardless of display format. Display modes round only the screen presentation unless you explicitly execute `RND`. Set flag `-51` (`-51 SF`) to switch the decimal point from `.` to `,` (European convention).

---

## 8. The RPN Stack, Command Line and Object Editor

### Reverse Polish Notation (RPN) Essentials
In RPN, you push operands onto the stack **before** invoking the operator. Because intermediate results remain visible on Levels 1–4 (and extend upward dynamically as memory permits), complex formulas require zero parentheses and zero `=` keypresses.

- **Single-argument operator** (`√x`, `SIN`, `1/x`, `LN`, `NEG`): replaces Level 1 with its output.
- **Two-argument operator** (`+`, `-`, `×`, `÷`, `y^x`): takes Level 2 as left operand and Level 1 as right operand, leaving the result in Level 1.
- **Example — Compute (18 + 6) ÷ (9 − 3):**
  ```text
  18 [ENTER] 6 [+]     → Level 1: 24
  9  [ENTER] 3 [-]     → Level 2: 24, Level 1: 6
  [÷]                  → Level 1: 4
  ```
- **Example — Parallel Impedance R∥ = (R₁⁻¹ + R₂⁻¹)⁻¹ for `470 Ω` and `1000 Ω`:**
  ```text
  470 [1/x] 1000 [1/x] [+] [1/x]   → 319.727891156
  ```
- **Signs & Scientific Notation:** Press `+/-` (`CHS`) to negate a mantissa or exponent; press `EEX` for `×10^` (e.g., `1.380649 EEX 23 +/-` enters `1.380649E-23`).

### Complete Stack Manipulation Reference

| Command | Stack Transition `( before → after )` | Description |
| :--- | :--- | :--- |
| `ENTER` | `( x → x x )` *(empty cmd line)* | Finishes command line or duplicates Level 1 |
| `SWAP` (`▶`) | `( x y → y x )` | Exchanges Levels 1 and 2 |
| `DROP` (`←`) | `( x → )` | Removes Level 1 (empty cmd line) |
| `DROP2` | `( x y → )` | Removes Levels 1 and 2 |
| `DROPN` | `( x_n ... x_1 n → )` | Drops top `n` stack items |
| `DUP` | `( x → x x )` | Duplicates Level 1 |
| `DUP2` | `( x y → x y x y )` | Duplicates Levels 2 and 1 |
| `DUPN` | `( x_n ... x_1 n → ... )` | Duplicates top `n` stack items |
| `OVER` | `( x y → x y x )` | Copies Level 2 above Level 1 |
| `ROT` | `( x y z → y z x )` | Rotates Level 3 to Level 1 |
| `ROLL` | `( x_n ... x_1 n → x_{n-1} ... x_1 x_n )` | Pulls Level `n` down to Level 1 |
| `ROLLD` | `( x_n ... x_1 n → x_1 x_n ... x_2 )` | Pushes Level 1 up to Level `n` |
| `PICK` | `( x_n ... x_1 n → x_n ... x_1 x_n )` | Copies Level `n` to Level 1 |
| `DEPTH` | `( ... → ... n )` | Pushes total stack depth `n` |
| `CLEAR` | `( ... → )` | Clears the entire stack |

### Recovery, Interactive Stack and Object Editor
- **`UNDO`:** Restores the entire stack from before the last operation (when Last-Stack is active — flag `-55` clear).
- **`LASTARG` (`ARG`):** Recalls the argument(s) consumed by the last command.
- **`CMD`:** Recalls any of the last 4 command lines for editing and re-execution.
- **Interactive Stack (`▲`):** Press Up Arrow (with empty command line) to scroll through arbitrary stack depths, then use `ECHO`, `VIEW`, `PICK`, `ROLL`, `ROLLD`, `DUPN`, `DRPN`, or `KEEP`. Press `ON` (`CANCEL`) to exit.
- **Object Editor (`▼` / `EDIT` / `VISIT`):** Press Down Arrow to edit Level 1 in the multi-line command-line editor, or `VISIT` to edit the contents of a named variable directly in place. Use `INS` to toggle insert/overwrite, `DEL`/`←` to delete, `ENTER` to save, or `ON` to cancel.

| Stage 1: Stack Before `ROT` | Stage 2: After `ROT` & `DEPTH` | Interactive Stack Browser (`▲`) |
| :---: | :---: | :---: |
| ![Stack Before ROT](User%20Guide%20Generated%20Pictures/ch08_stack_step1_before.png) | ![Stack After ROT and DEPTH](User%20Guide%20Generated%20Pictures/ch08_stack_step2_rot_depth.png) | ![Interactive Stack Environment](User%20Guide%20Generated%20Pictures/ch08_interactive_stack.png) |

---

## 9. Object Types and Emulated Memory Architecture

Every item on the stack or in a variable is a self-typed **Object**. Run `TYPE` to inspect Level 1's numeric type code.

| `TYPE` | Object Type | Syntax / Delimiters | Example |
| :---: | :--- | :--- | :--- |
| `0` | Real Number | Decimal / scientific | `-4.75E-3` |
| `1` | Complex Number | `( x, y )` or `( r, ∠θ )` | `(3, -4)` |
| `2` | Character String | `" ... "` | `"Filter OK"` |
| `3` | Real Array (Vector / Matrix) | `[ ... ]` or `[[ ... ]]` | `[[ 1 2 ] [ 3 4 ]]` |
| `4` | Complex Array | `[ (a,b) (c,d) ]` | `[ (1,2) (0,-1) ]` |
| `5` | List | `{ ... }` | `{ 10 "Hz" 'X^2' }` |
| `6` | Global Name | `'name'` | `'VOUT'` |
| `7` | Local Name | Inside `→ a b « ... »` | `x` |
| `8` | Program (User RPL) | `« ... »` | `« DUP * »` |
| `9` | Algebraic (Expr / Equation) | `' ... '` | `'R1*R2/(R1+R2)'` |
| `10` | Binary Integer | `# ...` (`h`/`d`/`o`/`b`) | `#FF0Ah` |
| `11` | Graphics Object (`GROB`) | `Graphic W x H` | `Graphic 131 x 64` |
| `12` | Tagged Object | `:tag: object` | `:Gain: 18.4` |
| `13` | Unit Object | `value_unit` | `9.80665_m/s^2` |
| `14` | XLIB Name | Library command token | `XLIB 2 0` |
| `15` | Directory | `DIR ... END` | Subdirectory |
| `16` | Library | Binary ROM/RAM library | Equation Library |
| `17` | Backup Object | Port backup snapshot | `:1:SNAP` |

### Key Object & Memory Commands
- **`OBJ→`** unpacks composite objects (lists, arrays, complex numbers, strings, tagged objects) onto the stack; **`→LIST`** packs the top `n` items into a list.
- **`→TAG` / `DTAG`** adds or removes a descriptive tag (`12.5 "Vout" →TAG` → `:Vout: 12.5`). Tagged numbers participate transparently in arithmetic (`:V: 12 :I: 2 ÷` → `6`).
- **`EVAL`** evaluates variables, runs programs, enters directories, or simplifies algebraics.
- **`VTYPE`** returns a variable's type code without recalling it; **`TVARS`** lists variables in the current directory matching a given type code (e.g., `8 TVARS` finds all programs).
- **`MEM`** triggers garbage collection and returns free bytes in User Memory (`32 KB` base on 48SX, `128 KB` base on 48GX).
- **`BYTES`** returns the 16-bit CRC checksum (`#hhhhh`) and exact byte size of Level 1 — ideal for verifying hand-entered programs.

| Self-Typed Objects on the Stack | Tagged Object (`→TAG`), `BYTES` Checksum & `MEM` |
| :---: | :---: |
| ![Object Types on Stack](User%20Guide%20Generated%20Pictures/ch09_object_types.png) | ![Tagged Object, BYTES and MEM](User%20Guide%20Generated%20Pictures/ch09_tagged_bytes_mem.png) |

---

## 10. Variables, Directories and Algebraic Evaluation

### Variables and the `VAR` Menu
- **Store (`STO`):** Push value to Level 2, quoted name `'R1'` to Level 1, press `STO`.
- **Define (`DEFINE`):** Push `'F(X)=X^2+2*X+1'` to Level 1 and execute `DEFINE` to create variable `F` immediately.
- **Evaluate vs Recall:** Pressing a variable's softkey in `VAR` **evaluates** it (pushes data, executes a program, or opens a subdirectory). Pressing **`RCL`** followed by its softkey (or `'NAME' RCL`) places the raw stored object onto the stack without executing it.
- **In-Place Variable Math:** `STO+`, `STO-`, `STO*`, `STO/`, `SNEG`, `SINV`, `SCONJ`, `INCR`, `DECR` update numeric variables directly (`10 'N' STO+` adds 10 to `N`).
- **Ordering and Deleting:** `{ R1 R2 FC } ORDER` arranges `VAR` menu tabs; `'X' PURGE` or `{ A B } PURGE` deletes variables; `CLVAR` deletes every non-directory variable in the current directory.

### Hierarchical Directories

```mermaid
flowchart TD
    HOME["HOME (Root Directory)"] --> ELEC["ELEC"]
    HOME --> PHYS["PHYS"]
    HOME --> UTILS["UTILS"]
    ELEC --> FILT["FILTERS (RC, FC, Q)"]
    ELEC --> RF["RF (VSWR, Z0)"]
    PHYS --> MECH["MECH (G, K, EKIN)"]
```

- **`'ELEC' CRDIR`** creates a subdirectory inside the current directory.
- Press the directory tab in `VAR` to enter it; **`UPDIR`** ascends one level; **`HOME`** jumps to the root; **`PATH`** returns the current path list (e.g., `{ HOME ELEC FILTERS }`).
- **Lookup Scope:** Evaluating an unqualified name searches the **current directory first**, then walks **upward toward `HOME`**. Storing (`STO`) always writes to the **current directory**.
- **`'TEMP' PGDIR`** deletes a subdirectory and all contents beneath it recursively.

### Algebraic Objects and Precedence
Algebraics enclosed in single quotes `'...'` represent symbolic **expressions** (`'2*π*F*L'`) or **equations** (`'V=I*R'`).
- **`EVAL`** substitutes known variables and performs automatic simplification (`X+0 → X`, `1*X → X`, `X-X → 0`).
- **`→NUM`** forces floating-point evaluation of constants (`π`, `e`) and transcendental expressions (`'COS(π/3)' →NUM` → `.5`).

**Precedence (Highest → Lowest):**
1. Parentheses `( ... )` and function calls `SIN( ... )`
2. Prefix unary operators (`-`, `√`, `INV`, `LN`, `SIN`, …)
3. Exponentiation `^` (right-associative: `2^3^2 = 512`)
4. Multiplication `*` and division `/` (left-associative)
5. Addition `+` and subtraction `-` (left-associative)
6. Relations (`=`, `≠`, `<`, `≤`, `>`, `≥`) and `|` (Where substitution)
7. Logical `AND`, `OR`, `XOR`, `NOT`

| Subdirectory `{ HOME ELEC }` & `PATH` | Exact Symbolic `'2*π*100'` vs `→NUM` |
| :---: | :---: |
| ![Subdirectory and PATH](User%20Guide%20Generated%20Pictures/ch10_directories_path.png) | ![Symbolic vs Numeric Evaluation](User%20Guide%20Generated%20Pictures/ch10_algebraic_eval_num.png) |

---

## 11. Common Math Functions and User-Defined Functions

| Group | Key Commands | Examples & Notes |
| :--- | :--- | :--- |
| **Powers & Roots** | `1/x`, `√x`, `x²`, `y^x`, `XROOT` (`x√y`) | `64 3 XROOT` → `4` |
| **Rational Approx** | `→Q`, `→Qπ` | `.375 →Q` → `'3/8'`; `1.0471975512 →Qπ` → `'1/3*π'` |
| **Exp & Log** | `EXP`, `LN`, `ALOG` (`10^x`), `LOG`, `EXPM`, `LNP1` | `EXPM` (eˣ − 1) & `LNP1` (ln(1 + x)) prevent cancellation loss for tiny `|x|` |
| **Hyperbolic** | `SINH`, `COSH`, `TANH`, `ASINH`, `ACOSH`, `ATANH` | Accept real, complex, or symbolic inputs |
| **Percent** | `%`, `%CH`, `%T` | `250 15 %` → `37.5`; `80 100 %CH` → `25` |
| **Trigonometry** | `SIN`, `COS`, `TAN`, `ASIN`, `ACOS`, `ATAN` | Governed by `DEG`, `RAD`, or `GRAD` mode |
| **Angle / HMS** | `D→R`, `R→D`, `→HMS`, `HMS→`, `HMS+`, `HMS-` | `45.5 →HMS` → `45.30` (45°30′00″) |
| **Combinatorics** | `!`, `COMB`, `PERM`, `RAND`, `RDZ` | `52 5 COMB` → `2598960`; `0 RDZ` seeds from clock |
| **Real Helpers** | `ABS`, `SIGN`, `IP`, `FP`, `FLOOR`, `CEIL`, `MOD`, `RND`, `TRNC`, `MAX`, `MIN`, `MANT`, `XPON` | `3.14159 2 RND` → `3.14`; `17 5 MOD` → `2` |

- **Symbolic Constants (`π`, `e`, `i`, `MAXR`, `MINR`):** Set **Flag `-2`** to keep symbolic constants unevaluated; set **Flag `-3`** to force numeric evaluation of functions of symbolic constants (`'SIN(π/4)' EVAL` → `.707106781187`).
- **User-Defined Functions:** Push `'ZRC(R,C,F)=√(R^2+(1/(2*π*F*C))^2)'` and press `DEFINE`. This stores `« → R C F '√(R^2+(1/(2*π*F*C))^2)' »` in `ZRC`, callable both from the RPN stack (`1000 1E-6 159.155 ZRC`) and symbolically inside algebraics, plots, derivatives, and HP Solve (`'ZRC(1000,1E-6,F)'`).

| `XROOT`, `COMB`, `→Q`, `MOD` & `MTH` Menu | User-Defined Function `F(X)=X^2+2*X+1` via `DEFINE` |
| :---: | :---: |
| ![Common Math Functions](User%20Guide%20Generated%20Pictures/ch11_math_prob_frac.png) | ![User-Defined Function Execution](User%20Guide%20Generated%20Pictures/ch11_user_defined_fn.png) |

---

## 12. Complex Numbers and 2D and 3D Vectors

### Complex Numbers
- **Rectangular (`RECT`):** `(3, -4)` represents 3 − 4i.
- **Polar (`POLAR`):** `(5, ∠-53.1301)` represents 5∠−53.13° (include `∠` on entry to supply polar form in any mode).
- **Commands:** `R→C` `( x y → (x,y) )`, `C→R` `( (x,y) → x y )`, `RE`, `IM`, `ABS` (modulus), `ARG` (phase angle), `CONJ` (conjugate), `SIGN` (unit phasor).
- Transcendental functions (`√x`, `LN`, `SIN`, `ASIN`, `y^x`) automatically produce complex outputs when needed (e.g., `-9 √x` → `(0, 3)`). Inside algebraics, `i` represents √(−1): `'(3+4*i)/(1-2*i)' EVAL` → `(-1, 2)`.

### 2D and 3D Vectors
- **Syntax:** 2D `[ x y ]` or `[ r ∠θ ]`; 3D `[ x y z ]`, cylindrical `[ r ∠θ z ]` (`CYLIN`), or spherical `[ ρ ∠θ ∠φ ]` (`SPHERE`).
- **Commands:** `→V2`, `→V3` (build vector from stack scalars), `V→` (unpack vector components), `DOT` (dot product), `CROSS` (3D cross product), `ABS` (Euclidean magnitude), `+`, `-`, scalar `*` / `/`.
- **Complex vs Vector:** Choose **complex numbers** for AC phasors, complex multiplication/division, and frequency response; choose **vectors** for 2D/3D mechanics, cross/dot products, and linear algebra.

| Complex `ABS`, `ARG` & Complex Division | 3D Vector `DOT`, `CROSS` & Euclidean `ABS` |
| :---: | :---: |
| ![Complex Math](User%20Guide%20Generated%20Pictures/ch12_complex_rect_polar.png) | ![3D Vector Dot and Cross Products](User%20Guide%20Generated%20Pictures/ch12_vectors_dot_cross.png) |

---

## 13. Unit Management and Dimensional Analysis

Unit objects bind a scalar magnitude to an SI or engineering unit with an underscore: `value_unit` (e.g., `120_km/h`, `470_nF`, `9.80665_m/s^2`).

- **`UNITS` Catalog (`LENG`, `AREA`, `VOL`, `TIME`, `SPEED`, `MASS`, `FORCE`, `ENRG`, `POWR`, `PRESS`, `TEMP`, `ELEC`, `ANGL`, `LIGHT`, `RAD`, `VISC`):**
  - **Unshifted tab:** attaches the unit (`100` then `m` → `100_m`).
  - **Left-Shift (`◀`) + tab:** converts Level 1 into that unit (`100_m` then `◀ ft` → `328.083989501_ft`).
  - **Right-Shift (`▶`) + tab:** divides Level 1 by that unit (`100_m` then `▶ s` → `100_m/s`).
- **Standard SI Prefixes:** All built-in units accept metric prefixes (`Y`..`y`, including `k`, `M`, `G`, `m`, `μ`, `n`, `p`).
- **Core Commands:**
  - `CONVERT`: `60_mi/h 1_m/s CONVERT` → `26.8224_m/s`
  - `UBASE`: reduces any unit to fundamental SI units (`1_hp UBASE` → `745.699871582_kg*m^2/s^3`)
  - `UVAL`: strips the unit, returning the plain real number
  - `UFACT`: factors a target unit out of a compound unit (`100_N*m/s 1_W UFACT` → `100_W`)
  - `→UNIT`: attaches Level 1's unit to Level 2's scalar
- **Temperature Nuance:** `CONVERT` converts absolute temperatures accurately (`100_°C 1_°F CONVERT` → `212_°F`), whereas compound units like `W/(m*°C)` treat `°C` as a temperature interval (`1_K = 1_°C`). Use **`TINC`** (increment a temperature by a delta, e.g., `20_°C 5_°C TINC` → `25_°C`) and **`TDELTA`** (compute difference between two temperatures, e.g., `100_°C 20_°C TDELTA` → `80_°C`) for relative temperature math.
- **Dimensional Safety & Custom Units:** Incompatible additions (`5_m + 3_s`) raise `Inconsistent Units`. Define your own unit by storing a unit object in a variable (e.g., `1852_m 'NM' STO`, then use `1_NM`).

| Stage 1: `UNITS` Category Catalog (`◀ 6`) | Stage 2: `CONVERT`, `UBASE` & `UFACT` Results |
| :---: | :---: |
| ![UNITS Catalog Menu](User%20Guide%20Generated%20Pictures/ch13_units_step1_catalog.png) | ![Unit Conversion Results](User%20Guide%20Generated%20Pictures/ch13_units_step2_convert.png) |

---

## 14. Binary Integers and Bitwise Arithmetic

Binary integers are unsigned integers of configurable width **1 to 64 bits** (default **64 bits**) prefixed by `#`.

- **Wordsize & Base:** `16 STWS` sets 16-bit width; `RCWS` recalls it. `HEX`, `DEC`, `OCT`, `BIN` choose the active base. Override per-entry with a suffix: `#1F0h`, `#255d`, `#377o`, `#101101b`. Convert with `R→B` and `B→R`.
- **Operations (at `8 STWS`, `HEX`):**
  - Modular arithmetic `+`, `-`, `*`, `/`: `#FFh #2h +` → `#1h`
  - Bitwise logic `AND`, `OR`, `XOR`, `NOT`: `#F0h #3Ch AND` → `#30h`
  - Shifts: `SL` / `SR` (1 bit), `SLB` / `SRB` (1 byte), `ASR` (arithmetic right shift preserving MSB)
  - Rotates: `RL` / `RR` (1 bit), `RLB` / `RRB` (1 byte)

> **Graphics Tip:** In plotting (`RES`) and `GROB`/`PICT` commands, binary integers (e.g. `#2d`, `{ #0 #0 }`) specify **pixel** steps/coordinates, while real numbers specify **user-unit** coordinates.

![16-Bit Hex Bitwise Operations](User%20Guide%20Generated%20Pictures/ch14_binary_hex_bitwise.png)
*Figure 14.1 — `16 STWS HEX`: `#F0h #3Ch AND` (`#30h`), `XOR` (`#CCh`), `#1234h RLB` (`#3412h`), and `#8000h ASR` (`#C000h`).*

---

## 15. Customizing Menus and the User Keyboard

### Custom Menus (`CST`) and Temporary Menus (`TMENU`)
Store a list into the reserved variable `CST` and press **`CST`** to display a custom 6-key toolbar:

```rpl
{
  { "dB" « LOG 20 * » }
  { "∥R" « INV SWAP INV + INV » }
  { "FC" « 2 π * * * INV » }
  'VOUT'
  CONVERT
  STD
} 'CST' STO
```
- Entries can be variable names, built-in commands, `{ "Lbl" action }` pairs, or `{ "Lbl" { unshifted left-shift right-shift } }` multi-action softkeys.
- `TMENU` activates a menu list temporarily without overwriting `CST`.

### User Keyboard (`USR` Mode)
Bind any object or program to any key location `rc.p` (`r` = row `1..9`, `c` = col `1..6`, `p` = plane `.1` unshifted, `.2` Left-Shift, `.3` Right-Shift, `.4` Alpha, `.5` Alpha-Left, `.6` Alpha-Right):
- **Assign:** `« →NUM » 51.2 ASN`
- **Enable:** Press `◀ USR` once for one-shot (`1USR`) or twice to lock (`USR`).
- **Manage:** `51.2 DELKEYS` removes one binding; `0 DELKEYS` clears all; `RCLKEYS` / `STOKEYS` back up and restore your complete keymap.

![Custom CST Softkey Menu](User%20Guide%20Generated%20Pictures/ch15_custom_cst_menu.png)
*Figure 15.1 — Active Custom Menu (`CST`) exposing user-defined `[DB]`, `[PAR]`, and `[SQ]` softkeys (`100` → `[DB]` = `40` dB).*

---

## 16. The 2D EquationWriter

The **EquationWriter** (`◀ EQUATION`) renders formulas in standard textbook 2D mathematical notation with stacked fractions, radical bars, superscripts, subscripts, integrals, derivatives, and summations.

### Entering and Navigating Equations
1. Press `◀ EQUATION` to open the full-screen 2D canvas.
2. Type variables, numbers, operators (`+`, `-`, `*`, `/`, `^`), and functions (`√x`, `SIN`, `LN`, `∫`, `∂`, `Σ`).
3. **Subexpression Cursor:** As you type, the cursor automatically tracks the active subexpression.
   - Press **`▶`** (Right Arrow) to expand the selection upward to the enclosing parent term (e.g., exiting a denominator or exponent without typing closing parentheses).
   - Press **`◀`** / **`▲`** / **`▼`** in Selection Mode to highlight any branch of the expression tree.
4. **Implicit vs Explicit Parentheses:** EquationWriter inserts implicit parentheses as you group terms with `▶`. You can still type explicit `( ... )` whenever you want manual grouping.
5. Press **`ENTER`** to push the completed algebraic object onto Stack Level 1 (or **`EVAL`** to evaluate it immediately).

### Editing Existing Equations and Subexpressions
- With an algebraic or unit object on Stack Level 1, press **`▼`** (or `▲` → `VIEW`) to view or edit it inside EquationWriter.
- Press **`←`** (Backspace) to delete the last symbol or undo the most recent operator wrapper.
- **Insert / Replace from Stack:** Highlight any subexpression and use `EDIT` / `EVAL` / `RULES` softkeys to simplify, differentiate, or apply algebraic rewrite rules to **only that selected branch** while keeping the rest of the equation untouched!

| Stage 1: Algebraic Quadratic Solution on Stack | Stage 2: 2D EquationWriter Textbook Rendering |
| :---: | :---: |
| ![Quadratic Formula on Stack](User%20Guide%20Generated%20Pictures/ch16_eqw_step1_stack.png) | ![Quadratic Formula in 2D EquationWriter](User%20Guide%20Generated%20Pictures/ch16_eqw_step2_2d_view.png) |

---

## 17. HP Solve Numerical Root Finder

**HP Solve** finds real numerical roots f(x) = 0 (or balances LHS(x) = RHS(x)) for any algebraic equation, expression, or User RPL program stored in the reserved variable **`EQ`**.

### Core Solving Workflow
1. Store your equation in `EQ` (e.g., `'V=I*R+I*R2' STEQ`, or via the `SOLVE` menu).
2. Open the **`SOLVR`** menu: each unknown variable in `EQ` appears automatically as a softkey tab.
3. **Enter known values:** Type a number and press the corresponding variable's softkey (e.g., `12` → `V`, `100` → `R`, `220` → `R2`).
4. **Solve for the unknown:** Press **`Left-Shift (◀)` + unknown variable softkey** (e.g., `◀ I`) → displays `I: .0375`.
5. **Inspect a variable:** Press **`Right-Shift (▶)` + variable softkey** to recall its stored value onto the stack.
6. **Check residual (`EXPR=`):** Press `EXPR=` to evaluate both sides of the equation using current variable values (`LHS - RHS` should be `0`).

### Supplying Initial Guesses and Interpreting Results
The HP Solve root finder combines secant, bisection, and quadratic interpolation methods:
- **No guess:** starts searching near `0` and scans outward.
- **Single guess:** store an approximate value in the unknown variable before pressing `◀ var` (helpful for equations with multiple roots, such as trigonometric or polynomial equations).
- **Bracketed range (`{ g1 g2 }` or `{ g1 g2 g3 }`):** store a list of 2 or 3 values into the unknown variable to restrict or steer the search interval (e.g., `{ 0 3.14 } 'X' STO`, then `◀ X`).
- **Watch intermediate iterations:** press any non-`ON` key (e.g., `▶`) while solving to display live trial guesses; press `ON` (`CANCEL`) to abort.

| Result Message | Meaning |
| :--- | :--- |
| `Zero` | Exact root found where LHS − RHS = 0 within 12-digit precision |
| `Sign Reversal` | Sign changes between two adjacent 12-digit representable numbers (exact root or vertical asymptote — check `EXPR=`) |
| `Extremum` | Found a local minimum or maximum of |LHS − RHS| that does not touch zero (no real root nearby) |
| `Bad Guess(es)` | Function undefined (e.g., `√(-1)` or `/0`) at initial guesses |
| `Constant?` | Function value did not change across trial points |

### Units, Linked Equations and Programmable `ROOT`
- **Solving with Units:** Store unit objects in your known variables (e.g., `12_V`, `470_Ω`) and optionally seed the unknown with a target unit (`1_mA 'I' STO`) so HP Solve returns the answer in `mA`.
- **Programmatic Root Finding (`ROOT`):** `'X^3-2*X-5' 'X' 2 ROOT` solves directly from the stack or inside a User RPL program without opening `SOLVR` → `2.09455148154`.
- **Solving a Program:** Store a program taking no stack arguments (reading global variables) into `EQ`, e.g., `« X SIN X .5 * - » STEQ`, and solve for `X` normally.

| Stage 1: `SOLVR` Variable Softkeys (`V=I*(R1+R2)`) | Stage 2: Press `◀ I` → Solved (`Zero`, `I: .0375`) | Programmatic `ROOT` Command |
| :---: | :---: | :---: |
| ![HP Solve Stage 1 SOLVR](User%20Guide%20Generated%20Pictures/ch17_solve_step1_solvr.png) | ![HP Solve Stage 2 Solved](User%20Guide%20Generated%20Pictures/ch17_solve_step2_solved.png) | ![Programmatic ROOT Result](User%20Guide%20Generated%20Pictures/ch17_solve_root_cmd.png) |

---

## 18. 2D Graphics, Plotting and Function Analysis

```mermaid
flowchart LR
    EQ["1. Store Equation(s) in EQ"] --> PT["2. Select Plot Type (FUNC/POLAR/PARAM/CONIC/TRUTH/STAT)"]
    PT --> RNG["3. Set Range & Resolution (PPAR: XRNG, YRNG, INDEP, RES)"]
    RNG --> DRW["4. ERASE & DRAW (or AUTO)"]
    DRW --> ENV["5. Picture Environment (TRACE, COORD, ZOOM, FCN Analysis)"]
```

### The `PPAR` Plot Parameter Variable
All 2D plot geometry lives in the reserved 7-element list **`PPAR`**:
```rpl
{ (xmin, ymin)  (xmax, ymax)  indep  res  axes  ptype  depend }
```
- **`(xmin, ymin)` / `(xmax, ymax)`:** lower-left and upper-right display corners (default `(-6.5, -3.1)` to `(6.5, 3.2)` — exact 1:10 pixel scaling on the 131×64 LCD).
- **`indep`:** independent variable name (default `'X'`), or a 3-element list `{ 'X' start end }` separating the plotting sweep from the visible display window.
- **`res`:** step resolution — a **real number** specifies step size in user units, whereas a **binary integer** (e.g. `#2d`) specifies step size in pixels (`#0d` = default 1 pixel).
- **`axes`:** intersection complex coordinate `(x0, y0)` or `{ (x0,y0) tick { "X" "Y" } }`.
- **`ptype`:** `FUNCTION`, `CONIC`, `POLAR`, `PARAMETRIC`, `TRUTH`, `BAR`, `HISTOGRAM`, or `SCATTER`.
- **`depend`:** dependent variable name (default `'Y'`).

### All Shared 2D Plot Types (HP 48SX and HP 48GX)

| Plot Type | Equation / Data Form | Classic Example |
| :--- | :--- | :--- |
| **`FUNCTION`** | `'f(X)'` or `'LHS(X)=RHS(X)'` (list `{ f1 f2 }` plots multiple curves) | `'SIN(X)/X'` |
| **`CONIC`** | Implicit quadratic in `X` and `Y` | `'X^2/16+Y^2/9=1'` |
| **`POLAR`** | Radius r(θ) vs independent angle (`RAD` recommended) | `'SIN(5*X)'` (5-petal rose) |
| **`PARAMETRIC`** | Complex-valued curve `'x(t) + i*y(t)'` | `'SIN(3*X)+(0,1)*COS(4*X)'` (Lissajous) |
| **`TRUTH`** | Boolean inequality in `X` and `Y` (set `RES = #2d` for fast rendering) | `'COS(2*√(X^2+Y^2))>0'` (ripples) |
| **`BAR` / `HISTOGRAM` / `SCATTER`** | Columns of statistical matrix `ΣDAT` | Dataset distribution & trend |

#### Multi-Stage 2D `FUNCTION` Plot Workflow (`'X^3/4-2*X'`)

| Stage 1: `PLOTR` Parameter Bar (`STEQ`, `FUNCTION`) | Stage 2: `ERASE DRAW` + Interactive `GRAPH` (`ZOOM`/`FCN`) |
| :---: | :---: |
| ![2D Function Plot Stage 1 Menu](User%20Guide%20Generated%20Pictures/ch18_plot_func_step1_menu.png) | ![2D Function Plot Stage 2 Cubic](User%20Guide%20Generated%20Pictures/ch18_plot_func_step2_cubic.png) |

#### Additional 2D Plot Engines (`CONIC`, `POLAR`, `PARAMETRIC`, `TRUTH`) and `PICT` Primitives

| `CONIC` Ellipse (`'X^2/16+Y^2/4=1'`) | `POLAR` Cardioid (`'1+COS(X)'`) |
| :---: | :---: |
| ![CONIC Ellipse](User%20Guide%20Generated%20Pictures/ch18_plot_conic_ellipse.png) | ![POLAR Cardioid](User%20Guide%20Generated%20Pictures/ch18_plot_polar_cardioid.png) |

| `PARAMETRIC` Figure-8 (`'2*SIN(X)+(0,1)*SIN(2*X)'`) | `TRUTH` Hyperbola (`'X^2-Y^2>2'`, `RES = #2d`) |
| :---: | :---: |
| ![PARAMETRIC Figure-8](User%20Guide%20Generated%20Pictures/ch18_plot_param_fig8.png) | ![TRUTH Hyperbola](User%20Guide%20Generated%20Pictures/ch18_plot_truth_hyperbola.png) |

![Programmatic PICT Drawing: DRAX, BOX, ARC, LINE](User%20Guide%20Generated%20Pictures/ch18_pict_grob_draw.png)
*Figure 18.5 — Direct vector primitives drawn on `PICT` via `ERASE DRAX`, `BOX`, `ARC`, and `LINE`.*

### Interactive Picture Environment (`ZOOM` and `FCN`)
Once a graph is drawn (or opened via `PICTURE`), move the crosshair with arrow keys and press the softkeys:
- **`(X,Y)` / `COORD`:** displays live cursor coordinates at the bottom of the LCD.
- **`TRACE`:** locks the crosshair onto the plotted curve while moving left/right.
- **`ZOOM`:** `Z-BOX` (draw zoom rectangle), `Z-IN` / `Z-OUT`, `X-AUTO` (autoscale vertical axis to fit visible X range), `ZDFLT` (restore default `-6.5..6.5`), `ZLAST` (undo last zoom).
- **`FCN` (Numerical Function Analysis — `FUNCTION` plots):**
  - **`ROOT`:** finds a root near the crosshair and pushes it onto the stack
  - **`ISECT`:** finds the intersection of two plotted curves near the crosshair
  - **`SLOPE`:** computes numerical derivative dy/dx at the cursor
  - **`AREA`:** integrates between the marked point (`MARK`) and cursor, shading the region
  - **`EXTR`:** locates a local minimum or maximum near the cursor
  - **`F(X)` / `F'`:** evaluates f(x) or plots the symbolic derivative curve directly

### `PICT` and Graphics Objects (`GROB`)
The screen canvas is stored in the reserved graphics object **`PICT`** (default 131×64 pixels, resizable with `PDIM` up to available RAM for scrollable large plots).
- **Drawing Commands:** `LINE`, `TLINE` (XOR toggle line), `BOX`, `ARC`, `PIXON`, `PIXOFF`, `PIX?`, `LABEL`, `DRAX`, `ERASE`.
- **Bit-Blit & Capture:**
  - `PICT RCL` pushes a copy of the current canvas (`GROB`) onto the stack; `'IMG' STO` saves it.
  - `PICT STO` displays a saved `GROB` on `PICT`; `GOR` (OR), `GXOR` (XOR), `REPL` (overwrite) composite `GROB` sprites at any pixel coordinate `{ #x #y }`.
  - `"Title" 2 →GROB` renders text into a `GROB` (font sizes `1` small, `2` medium, `3` large).
  - `LCD→` captures the raw 131×64 display; `→LCD` writes a `GROB` directly to the LCD (`0 FREEZE` keeps it visible until a keypress).

---

## 19. Matrices, MatrixWriter and Linear Algebra

The emulated HP 48SX and HP 48GX ROMs feature a full numerical array engine supporting **1D vectors** and **2D matrices** with either **real** (`TYPE 3`) or **complex** (`TYPE 4`) entries. Note the important structural distinction:
- **1D Vector (`n` elements):** `[ 2 -5 7 ]` — `SIZE` returns `{ 3 }`.
- **2D Row Matrix (`1 × n`):** `[[ 2 -5 7 ]]` — `SIZE` returns `{ 1 3 }`.
- **2D Column Matrix (`n × 1`):** `[[ 2 ] [ -5 ] [ 7 ]]` — `SIZE` returns `{ 3 1 }`.
- **2D Matrix (`r × c`):** `[[ 1 2 3 ] [ 4 5 6 ]]` — `SIZE` returns `{ 2 3 }`.

### Entering and Editing Matrices with `MatrixWriter` (`▶ MATRIX`)
The built-in **MatrixWriter** (`Right-Shift + ENTER`) is a spreadsheet-style editor for creating and modifying vectors and matrices interactively:
1. Press **`▶ MATRIX`** (`]` then `Enter`) to open an empty grid (`row 1, col 1` highlighted).
2. Type a real or complex number (e.g., `2`, `(1,-3)`) and press **`ENTER`**:
   - **`GO→` (default):** advances right to the next column in the current row; press `▼` to start row 2 (all subsequent rows automatically wrap at that width!).
   - **`GO↓`:** advances downward down the current column.
   - **`VEC`:** toggle active to create a 1D vector instead of a 2D matrix.
3. **Editing & Resizing Controls Inside MatrixWriter:**
   - **`EDIT`:** edit the highlighted cell's value in the command line.
   - **`←WID` / `WID→`:** narrow or widen column display width on the LCD to see more columns or more decimal digits.
   - **`+ROW` / `-ROW`** and **`+COL` / `-COL`** (on Page 2 via `NXT`): insert a zero-filled row/column or delete the current row/column.
   - **`DEL`:** deletes the current element (shifting remaining row elements left).
4. Press **`ENTER`** with an **empty command line** to place the completed matrix onto Stack Level 1 (or **`ON`** / `CANCEL` to discard).
5. **Editing an Existing Matrix:** With a matrix on Level 1, press **`▼`** (`EDIT`) or **`▲`** → **`VIEW`** to reopen it directly inside `MatrixWriter`.

### Creating and Reshaping Matrices from the Stack or Programs
- **Direct Command Line:**
  - Real 2×3 matrix: `[[ 1 2 3 ] [ 4 5 6 ]]`
  - Complex 2×2 matrix: `[[ (1,2) (0,-1) ] [ (3,0) (2,-2) ]]`
- **Programmatic Assembly (`→ARRY` / `ARRY→`):**
  ```text
  2 3 5 -1 { 2 2 } →ARRY     → [[ 2 3 ] [ 5 -1 ]]
  ```
  `ARRY→` reverses the operation, pushing all elements in row-major order followed by `{ r c }`.
- **Standard Generators & Redimensioning:**
  - `3 IDN` → 3 × 3 identity matrix `[[ 1 0 0 ] [ 0 1 0 ] [ 0 0 1 ]]`.
  - `{ 2 4 } 0 CON` → 2 × 4 zero matrix (pass any constant scalar `x` to fill).
  - `M { 3 2 } RDM` → reshapes `M` to `3 × 2` (padding extra cells with `0` or truncating excess elements).
  - `M SIZE` → returns `{ rows cols }` (or `{ len }` for a vector).

### Indexing, Submatrices and Algebraic Array Expressions
All HP 48 array indices are **1-based** (`row = 1..m`, `col = 1..n`):
- **Single Element Access (`GET` / `PUT`):**
  - `M { 2 3 } GET` → reads element m₂,₃.
  - `M { 2 3 } 99 PUT` → returns a copy of `M` with m₂,₃ replaced by `99`.
  - Flat sequential index works too: on a 2×3 matrix, `M 5 GET` reads element 5 (`row 2, col 2`).
- **Loop Traversal (`GETI` / `PUTI`):** Read or update the element at index `k` and automatically increment `k` to the next cell; when wrapping past the final cell back to `1`, the ROM sets **System Flag `-64`** (`-64 FS?`), making full-matrix loops effortless in User RPL!
- **Submatrix Extraction and Replacement (`SUB` / `REPL`):**
  - `M { 1 2 } { 2 3 } SUB` extracts the 2 × 2 block from `(row 1, col 2)` through `(row 2, col 3)`.
  - `M { 2 1 } B REPL` overwrites a slice of `M` starting at `(row 2, col 1)` with submatrix `B`.
- **Using Matrix Elements Inside Algebraics:** If a matrix is stored in variable `M`, you can reference any cell symbolically inside formulas and equations: `'M(1,1)*X + M(1,2)*Y = 10'`.

### Complete Common Matrix Operations Table (`SX` and `GX`)

| Command | Stack Effect `( Before → After )` | Mathematical Operation |
| :--- | :--- | :--- |
| **`+`**, **`-`** | `( A B → A±B )` | Element-wise sum or difference (requires identical dimensions) |
| **`*`** | `( A B → A·B )` or `( A k → k·A )` | Matrix-matrix / matrix-vector product (inner dims must match) or scalar scaling |
| **`/`** (`÷`) | `( B A → A⁻¹·B )` or `( A k → A/k )` | Solves linear system A · X = B via LU pivoting (or divides by scalar `k`) |
| **`1/x`** (`INV`) | `( A → A⁻¹ )` | Exact inverse of square non-singular matrix `A` |
| **`DET`** | `( A → det(A) )` | Determinant of square real or complex matrix `A` |
| **`TRN`** | `( A → Aᴴ )` | Transpose of real matrix; **conjugate (Hermitian) transpose** of complex matrix! |
| **`CONJ`** | `( A → A* )` | Element-wise complex conjugate *(combine `TRN CONJ` for plain non-conjugated transpose!)* |
| **`RE`** / **`IM`** | `( A → Re(A) / Im(A) )` | Real or imaginary part matrix of a complex array |
| **`R→C`** / **`C→R`** | `( R I → R+iI )` / `( C → R I )` | Combine two real matrices into a complex matrix, or split a complex matrix |
| **`ABS`** | `( A → ‖A‖_F )` | Frobenius norm √(∑ |aᵢⱼ|²) (Euclidean length for vectors) |
| **`RNRM`** / **`CNRM`** | `( A → norm )` | Row-sum norm (maxᵢ ∑ⱼ |aᵢⱼ|) and column-sum norm (maxⱼ ∑ᵢ |aᵢⱼ|) |
| **`IDN`** / **`CON`** | `( n → I_n )` / `( {r c} x → M )` | Identity matrix and constant-filled array generators |
| **`RDM`** / **`SIZE`** | `( A {r c} → B )` / `( A → {r c} )` | Reshape array dimensions or query dimensions |
| **`GET`** / **`PUT`** | `( A pos → val )` / `( A pos v → A' )` | Read or replace an element by `{ r c }` or flat 1-based index |
| **`SUB`** / **`REPL`** | `( A p1 p2 → S )` / `( A p S → A' )` | Extract or overwrite rectangular submatrix slice |
| **`RSD`** | `( B A X → B - A·X )` | Computes solution residual using **15-digit extended internal accumulation** |

### Solving Linear Systems (A · X = B), Residuals and Ill-Conditioning
To solve any square linear system A · X = B (with vector B for one system, **or an n × k matrix B to solve k right-hand sides simultaneously!**), push `B` to Level 2, square matrix `A` to Level 1, and press **`÷`**:

```text
Example 1 — 2×2 System:
  2x + 3y = 8
  5x -  y = 3

[ 8 3 ] [ENTER]
[[ 2 3 ] [ 5 -1 ]] [ENTER]
[÷]                         → [ 1 2 ]          (x = 1, y = 2)

Example 2 — 3×3 System + High-Precision Accuracy Check (RSD):
  [[ 2 -1 1 ] [ 3 3 9 ] [ 3 3 5 ]] 'A' STO
  [ -1 0 4 ]                       'B' STO
  B A /                            'X' STO     → [ 1 2 -1 ]
  B A X RSD                                    → [ 0 0 0 ]  (exact 15-digit check!)
```

- **Why `B A ÷` beats `A⁻¹ · B`:** Internally `B A ÷` performs **LU factorization with partial pivoting**, running faster and introducing far less rounding error than explicitly inverting `A` first.
- **Iterative Refinement for Ill-Conditioned Matrices:** If `B A X RSD` returns a small non-zero residual `R`, improve `X` by one refinement step: `X R A ÷ +`!
- **Singular / Near-Singular Matrices:** If `A` is singular (`DET = 0`), `÷` or `INV` raises `Infinite Result` unless **Flag `-22`** is set (in which case the ROM perturbs tiny pivots to `MINR` and returns an approximate pseudo-inverse — always check `DET` and `RSD`!).

| Stage 1: Entering Matrix Cells in `MatrixWriter` (`▶ ENTER`) | Stage 2: Linear System `B A ÷` → `[ 1 2 ]` & `DET` |
| :---: | :---: |
| ![MatrixWriter Spreadsheet Editor](User%20Guide%20Generated%20Pictures/ch19_matrix_step1_writer.png) | ![Linear System Matrix Solution on Stack](User%20Guide%20Generated%20Pictures/ch19_matrix_step2_solve.png) |

### Advanced Linear Algebra & Decompositions (HP 48GX ROM)
When running an **HP 48GX ROM** in XWay48, the matrix engine adds a complete numerical linear algebra toolkit (also summarized in [Section 27](#27-hp-48gx-rom-profile-input-forms-3d-graphics-equation-library-advanced-math-and-virtual-banked-port-2)):
- **Gaussian Elimination & Row/Column Operations:**
  - **`RREF`:** reduces any augmented matrix `[ A | B ]` directly to Reduced Row Echelon Form (`[[ 2 3 8 ] [ 5 -1 3 ]] RREF` → `[[ 1 0 1 ] [ 0 1 2 ]]`).
  - **`RSWP`** `( A i j → A' )` swaps rows `i` and `j`; **`RCI`** `( A c i → A' )` multiplies row `i` by scalar `c`; **`RCIJ`** `( A c i j → A' )` adds `c × row_i` into `row_j`.
  - **`ROW+` / `ROW-` / `COL+` / `COL-` / `CSWP` / `ROW→` / `→ROW` / `COL→` / `→COL` / `DIAG→` / `→DIAG`:** build, split, insert, or remove rows, columns, and diagonals cleanly.
- **Matrix Characterizations & Conversions:**
  - **`RANK`** (numerical rank), **`COND`** (1-norm condition number κ₁(A) — large values warn of ill-conditioning!), **`TRACE`** (∑ aᵢᵢ), **`SNRM`** (largest singular value), **`SRAD`** (spectral radius max |λᵢ|), **`AXL`** (matrix ↔ nested list), **`RANM`** (random test matrix).
- **Factorizations, Eigenvalues and Overdetermined Least-Squares:**
  - **`EGV` / `EGVL`:** eigenvectors & eigenvalues (`[[ 4 1 ] [ 2 3 ]] EGVL` → `[ 5 2 ]`).
  - **`LU`** (`A → L U P`), **`QR`** (`A → Q R P`), **`LQ`** (`A → L Q P`), **`SCHUR`** (`A → Q T`), **`SVD` / `SVL`** (`A → U V [σ]`).
  - **`LSQ`** `( B A → X )`: computes the minimum-norm least-squares solution to overdetermined (m > n) or underdetermined (m < n) systems A · X ≈ B!

---

## 20. Statistics, Regression and Probability Distributions

### Building and Managing `ΣDAT`
Statistical calculations operate on the reserved matrix **`ΣDAT`** (one row per observation, one column per variable):
- **`Σ+`** appends a real number (1-variable) or a row vector `[ x y ... ]` (multi-variable) to `ΣDAT`.
- **`Σ-`** removes the last row and places it back on the stack.
- **`CLΣ`** clears `ΣDAT`; **`NΣ`** returns the observation count.
- **`COLΣ`** chooses which column(s) act as independent `X` and dependent `Y` (e.g., `1 2 COLΣ` uses column 1 as X and column 2 as Y).

### Single-Variable and Paired-Sample Statistics

| Metric | Commands | Description |
| :--- | :--- | :--- |
| **Central Tendency** | `MEAN`, `TOT` | Column arithmetic means and column sums |
| **Spread (Sample)** | `SDEV`, `VAR` | Unbiased sample standard deviation (n − 1) and variance |
| **Spread (Population)** | `PSDEV`, `PVAR` | Population standard deviation (n) and variance |
| **Extrema & Sums** | `MINΣ`, `MAXΣ`, `ΣX`, `ΣY`, `ΣX2`, `ΣY2`, `ΣXY` | Column extrema and raw summation registers |
| **Bivariate Models** | `LINFIT`, `LOGFIT`, `EXPFIT`, `PWRFIT`, `BESTFIT` | Linear (y = b + mx), logarithmic, exponential, power, or automatic best-R² fit |
| **Regression Output** | `LR`, `PREDV` / `PREDY`, `CORR`, `COV`, `PCOV` | Intercept & slope, predicted `y` from `x`, Pearson r, sample/pop covariance |
| **Frequency Bins** | `BINS` | `( x_min width count → counts out_of_range )` for histograms |

### Upper-Tail Probability Distributions
All four built-in distribution functions compute the **upper-tail probability** P(X > x):
- **`UTPN`** (Normal): `( mean variance x → P )` — e.g., `0 1 1.96 UTPN` → `.0249978951482`
- **`UTPT`** (Student's t): `( df t → P )`
- **`UTPC`** (Chi-Square χ²): `( df x → P )`
- **`UTPF`** (Snedecor's F): `( df1 df2 F → P )`

| Stage 1: `LINFIT`, `LR` & `CORR` (`r = 0.9988`) | Stage 2: `SCATRPLOT` of `ΣDAT` | Probability Tails (`UTPN`, `UTPT`, `UTPC`) |
| :---: | :---: | :---: |
| ![Linear Regression and Correlation](User%20Guide%20Generated%20Pictures/ch20_stat_step1_lr.png) | ![Scatter Plot of ΣDAT](User%20Guide%20Generated%20Pictures/ch20_stat_step2_scatter.png) | ![Upper-Tail Probability Distributions](User%20Guide%20Generated%20Pictures/ch20_prob_utpn.png) |

---

## 21. Symbolic Algebra and Calculus

### Symbolic Equation Solving and Manipulation
- **`ISOL`:** Isolates a variable occurring once (or linearly collectable) in an equation or expression:
  ```text
  'V=I*(R1+R2)' 'R2' ISOL   → 'R2=V/I-R1'
  ```
- **`QUAD`:** Solves a quadratic expression for a chosen variable:
  ```text
  'A*X^2+B*X+C' 'X' QUAD    → 'X=(-B+s1*√(B^2-4*A*C))/(2*A)'
  ```
  *(Set **Flag `-1`** to select the principal sign `+1` instead of arbitrary sign parameter `s1`; set **Flag `-2`** for principal trigonometric solutions without arbitrary integer `n1`.)*
- **`SHOW`:** Expands hidden user-defined variable references inside an algebraic (`'EXPR' 'VAR' SHOW`).
- **`COLCT` / `EXPAN`:** Collects like terms (`COLCT`) or expands products, powers, and trig/hyperbolic identities (`EXPAN`: `'(X+2)^3' EXPAN` → `'X^3+6*X^2+12*X+8'`).
- **`|` (Where Substitution):** Evaluates an expression after substituting temporary values without creating global variables:
  ```text
  'X^2+2*X*Y' { X 3 Y 4 } |   → 33
  ```
- **Interactive `RULES` Engine:** Inside EquationWriter (or via `ALGEBRA`), highlight any subexpression to apply targeted algebraic identities — distributive expansion/factoring (`D→`, `←D`), fraction merging (`M`), double negation, sign distribution, trig/hyperbolic/log identities — or build custom pattern-based rewrites using **`↓MATCH`**, **`↑MATCH`**, and **`APPLY`**.

### Symbolic and Numerical Calculus
1. **Differentiation (`∂`):**
   - Stack form: `'X^3*SIN(X)' 'X' ∂` → `'3*X^2*SIN(X)+X^3*COS(X)'`.
   - Stepwise differentiation: wrap `'∂X(X^3*SIN(X))'` and press `EVAL` repeatedly to inspect intermediate product/chain steps.
   - Custom derivatives: for a user function `MYF(x)`, store its derivative rule in `derMYF` so `∂` knows how to differentiate `MYF` symbolically!

| Symbolic `ISOL` & `EXPAN` | Symbolic Derivative `∂` & Order-4 `TAYLR` Expansion |
| :---: | :---: |
| ![Symbolic ISOL and EXPAN](User%20Guide%20Generated%20Pictures/ch21_algebra_isol_expan.png) | ![Symbolic Derivative and Taylor Expansion](User%20Guide%20Generated%20Pictures/ch21_calculus_deriv_taylr_int.png) |
2. **Taylor Polynomial (`TAYLR`):**
   - `( expr var order → poly )`: expands `expr` in powers of `var` around `0`:
     ```text
     'COS(X)' 'X' 6 TAYLR   → '1-1/2*X^2+1/24*X^4-1/720*X^6'
     ```
3. **Finite Summation (`Σ`):**
   - `'Σ(K=1,10,K^2)' →NUM` → `385`.
4. **Integration (`∫`):**
   - **Symbolic:** `'∫(0,X,3*T^2,T)' EVAL` → `'X^3'` (handles polynomials and integrable standard forms).
   - **Numerical (Adaptive Romberg Quadrature):** `'∫(0,π,SIN(X),X)' →NUM` → `2`.
   - **Controlling Accuracy:** Numerical integration accuracy is governed directly by your display mode (`STD` targets maximum 12-digit accuracy; `4 FIX` targets ~4 decimal digits and runs dramatically faster!). Stack form: `lower upper 'integrand' 'var' ∫`.

---

## 22. Emulated Real-Time Clock, Alarms and Date and Time Arithmetic

XWay48 locks the emulated HP 48's internal 8192 Hz RTC ticks (`TICKS`) continuously to your host computer's wall clock with zero drift.

### Clock Display and Formatting
- **Show / Hide Status-Bar Clock:** Execute `-40 SF` to display date & time on the LCD status line (`-40 CF` hides it).
- **24-Hour vs 12-Hour Format:** `-41 SF` = 24-hour clock; `-41 CF` = 12-hour AM/PM.
- **Date Format:** `-42 SF` = `DD.MMYYYY` (European); `-42 CF` = `MM.DDYYYY` (US).
- **Commands:** `DATE` (returns `MM.DDYYYY` or `DD.MMYYYY`), `TIME` (returns `HH.MMSS`), `TICKS` (returns 64-bit binary count of 1/8192 s ticks since 15 Oct 1582), `→DATE`, `→TIME`, `CLKADJ`.

### Date and Time Arithmetic
- **`DATE+`** adds (or subtracts) a number of days to a date: `11.282026 30 DATE+` → `12.282026`.
- **`DDAYS`** computes exact calendar days between two dates: `1.012026 12.312026 DDAYS` → `364`.
- **`HMS+` / `HMS-`** adds or subtracts hours-minutes-seconds (`1.4530 0.2545 HMS+` → `2.1115`).
- **`→HMS` / `HMS→`** converts decimal hours/degrees to and from `HH.MMSS` (`2.75 →HMS` → `2.45`).

### Appointment and Control Alarms
- **Appointment Alarm (`STOALARM`):** Push `{ date time "Message" repeat_ticks }` (or omit `repeat_ticks` for one-shot) and execute `STOALARM`. When due, the calculator beeps, displays the message, and activates the alert annunciator; press `ACK` or `ACKALL` to dismiss.
- **Control Alarm:** Put an executable program `« ... »` instead of a message string in element 3 to schedule unattended program execution (such as periodic data logging).
- **Managing Alarms:** `FINDALARM`, `RCLALARM`, `DELALARM`. If a short-interval repeating control alarm ever runs away, hold `ON` or clear/delete it via `DELALARM` (or `File → Warm Reset` if needed).

![Date, Time TSTR, DDAYS and HMS Arithmetic](User%20Guide%20Generated%20Pictures/ch22_date_time_math.png)
*Figure 22.1 — Live `DATE TIME TSTR`, calendar span `DDAYS` (`364`), and `2.75 →HMS` (`2.45`).*

---

## 23. User RPL Programming: Fundamentals, Control Flow, UI and Errors

A **User RPL** program is an object delimited by **`« ... »`** containing values, variables, commands, and structured control blocks. Execution proceeds strictly left-to-right on the RPN stack.

### Entering, Storing, Running and Debugging
1. Press `◀ « »` (displays `PRG` indicator). Inside program entry, command keys insert their token names rather than executing immediately.
2. Press `ENTER` to place the program on Level 1, then `'MYPROG' STO` to save it.
3. Run it by pressing its `VAR` softkey; recall its source without running via `'MYPROG' RCL`, or edit in place via `'MYPROG' VISIT`.
4. **Local Variables (`→ a b « ... »`):** Pops `n` values from the stack into lexically scoped local names (visible inside the immediately following `« ... »` program or `'...'` algebraic, and inside subroutines called from it). Local variables are automatically discarded upon exit and never clutter `VAR`!
5. **Single-Step Debugger:**
   - Insert `HALT` inside a program (or use `PRG` → `RUN` → `DBUG` with `'MYPROG'` on Level 1).
   - While paused (`HALT` indicator on): `SST` steps one instruction (treating subroutines as one step); `SST↓` steps *into* subroutines; `NEXT` previews the next instruction(s); `CONT` resumes full-speed execution; `KILL` aborts all halted programs.

### Tests, Conditionals and Loops
Any **non-zero real** is **True** (`1`); **`0`** is **False**.
- **Comparisons:** `==` (value equality), `≠`, `<`, `≤`, `>`, `≥`, `SAME` (exact type + value equality, never returns an algebraic).
- **Logic:** `AND`, `OR`, `XOR`, `NOT`.
- **Conditional Structures:**
  ```rpl
  IF test THEN true_branch END
  IF test THEN true_branch ELSE false_branch END

  CASE
    test1 THEN branch1 END
    test2 THEN branch2 END
    default_branch
  END

  test obj IFT                   @ Compact one-liner If-Then
  test true_obj false_obj IFTE   @ Compact If-Then-Else (works in algebraics too!)
  ```
- **Definite Loops:**
  ```rpl
  1 10 START ... NEXT            @ Repeats 10 times, no loop variable
  1 10 START ... 2 STEP          @ Repeats with increment 2 (negative step counts down)
  1 10 FOR k ... NEXT            @ Counter local variable k = 1, 2, ..., 10
  10 0 FOR k ... -2 STEP         @ Counter local variable k = 10, 8, ..., 0
  ```
- **Indefinite Loops:**
  ```rpl
  DO body UNTIL exit_test END          @ Always executes body at least once
  WHILE continue_test REPEAT body END  @ Evaluates test before first iteration
  ```

### Flags, Interactive I/O and Error Trapping
- **User Flags (`1..64`) & System Flags (`-1..-64`):** `SF` (set), `CF` (clear), `FS?` (test set), `FC?` (test clear), `FS?C` (test & clear), `FC?C` (test & clear).
- **Save & Restore Complete Flag State:** `RCLF` pushes `{ #system #user }`; `STOF` restores all 128 flags atomically before your program returns!
- **Interactive I/O Commands:**
  - `"Enter R (Ohms):" PROMPT` — halts program with message until user enters value(s) and presses `CONT`.
  - `"Freq (Hz):" "1000" INPUT` — opens pre-filled command line and returns the entered string (follow with `OBJ→` to parse as a number).
  - `obj line DISP` — writes text to LCD display row `1..7` (use `CLLCD` to clear first, `0 FREEZE` to freeze display until keypress).
  - `freq dur BEEP` — sounds piezo tone (e.g., `880 .15 BEEP`).
  - `n WAIT` — pauses `n` seconds; `0 WAIT` waits for any key and returns its `rc.p` keycode; `-1 WAIT` waits for a key without returning a code.
  - `KEY` — non-blocking poll: pushes `rc.p 1` if a key is waiting, or `0` otherwise.
  - `OFF` — turns the calculator off programmatically (resumes at the next instruction when `ON` is pressed).
- **Structured Error Trapping (`IFERR`):**
  ```rpl
  IFERR
    risky_code
  THEN
    "Error: " ERRM + 1 DISP   @ ERRN gives binary error code, ERRM gives message
  ELSE
    success_code              @ Optional ELSE runs only when no error occurred
  END
  ```
  Raise custom errors with `"Input must be > 0" DOERR` (or `0 DOERR` to abort silently; `ERR0` clears last error).

![User RPL Program, BYTES Checksum and RCLF Flag Snapshot](User%20Guide%20Generated%20Pictures/ch23_rpl_program_bytes.png)
*Figure 23.1 — User RPL loop program with its `BYTES` 16-bit checksum/size and full `RCLF` system/user flag bitmasks.*

---

## 24. Original User RPL Engineering Cookbook

Every program below is 100% original and runs identically on both **HP 48SX** and **HP 48GX**.

### 1. Iterative Fibonacci with Execution Benchmark (`FIB`)
Input: integer `n` on Level 1 → Output: tagged `:Fib:` value and `:Sec:` runtime using hardware `TICKS`.
```rpl
« TICKS SWAP → t0 n
  « 0 1
    1 n START
      SWAP OVER +
    NEXT
    DROP
    "Fib" →TAG
    TICKS t0 - B→R 8192 /
    "Sec" →TAG
  »
» 'FIB' STO
```

![Cookbook FIB Program Execution Output](User%20Guide%20Generated%20Pictures/ch24_cookbook_fib.png)
*Figure 24.1 — Running the original User RPL `FIB` cookbook program (`12 FIB` → `:Fib: 144`, `20 FIB` → `:Fib: 6765`).*

### 2. Newton-Raphson Solver with Residual Guard (`NEWT`)
Input: `'expr'` (Level 3), `'var'` (Level 2), initial guess `x0` (Level 1) → Output: root `x`.
```rpl
« → f v x
  « f v ∂ → df
    « 1 40 START
        f v x 2 →LIST | →NUM
        df v x 2 →LIST | →NUM
        / x SWAP - DUP x - ABS → xnew err
        xnew 'x' STO
        IF err 1E-11 < THEN 40 END
      NEXT
      x
    »
  »
» 'NEWT' STO
```
*Try:* `'X^3-2*X-5' 'X' 2 NEWT` → `2.09455148154`.

### 3. RC Low-Pass Filter Magnitude (dB) and Phase (`RCBD`)
Input: `R` (Ω, Level 3), `C` (F, Level 2), `f` (Hz, Level 1) → Output: `:dB:` and `:Deg:`.
```rpl
« RCLF → r c f flg
  « DEG
    2 π * f * r * c * → wrc
    « 1 wrc SQ + √ INV LOG 20 * "dB" →TAG
      wrc NEG ATAN "Deg" →TAG
    »
    flg STOF
  »
» 'RCBD' STO
```
*Try:* `1000 1E-6 159.155 RCBD` → `:dB: -3.0103`, `:Deg: -45.000…`.

### 4. Safe List Bubble Sort and Median (`LMED`)
Input: list of real numbers `{ 14 3 9 21 7 }` → Output: exact median (works on both SX and GX without requiring GX's built-in `SORT`).
```rpl
« OBJ→ → n
  « n →LIST → lst
    « 1 n 1 - FOR i
        1 n i - FOR j
          lst j GET lst j 1 + GET
          IF > THEN
            lst j GET lst j 1 + GET
            lst SWAP j PUT
            SWAP j 1 + PUT 'lst' STO
          END
        NEXT
      NEXT
      IF n 2 MOD 1 == THEN
        lst n 1 + 2 / GET
      ELSE
        lst n 2 / GET lst n 2 / 1 + GET + 2 /
      END
    »
  »
» 'LMED' STO
```

### 5. Interactive Damped Wave Plot on `PICT` (`WAVE`)
Draws a pixel-crisp damped cosine directly onto `PICT` and freezes until any key is pressed.
```rpl
« RCLF → flg
  « RAD { #0d #0d } PVIEW
    #131d #64d BLANK PICT STO
    0 130 FOR px
      px 10 / → x
      32 x NEG .25 * EXP x 2 * COS * 26 * - IP → py
      PICT px R→B py R→B 2 →LIST PIXON
    NEXT
    0 FREEZE
    flg STOF
  »
» 'WAVE' STO
```

### 6. State-Preserving Wrapper Pattern (`SAFE`)
Pass any program `« ... »` on Level 1 to execute it while guaranteeing that angle mode, display mode, coordinate mode, and all user/system flags are restored even if an error occurs:
```rpl
« RCLF SWAP → flg prog
  « IFERR prog EVAL THEN
      flg STOF
      ERRN DOERR
    ELSE
      flg STOF
    END
  »
» 'SAFE' STO
```

---

## 25. Virtual Serial and IR IO, Emulated Printing and Virtual Expansion Cards

In XWay48, all external interfaces exposed by the ROM — wire RS-232 serial, infrared printing, and expansion memory ports — are **software-simulated** through host OS files and virtual PTY/serial pipes.

### Emulated Printing Streams (Wire Serial & IR)
- **Output Channel Flag (`-33`):** Clear (`-33 CF`) routes ROM print output to the simulated **IR stream** (matching the thermal printer protocol); Set (`-33 SF`) routes output as plain text/bytes to the **Wire serial PTY** (`--terminal` / `--line`), where any host terminal or capture tool can log it directly!
- **ROM Print Commands:** `PR1` (emit Level 1), `PRST` (emit full stack), `PRVAR` (emit named variable), `PRLCD` (emit LCD bitmap), `PRSTC` (compact stack), `CR` (newline), `DELAY` (inter-line delay in seconds).
- **`PRTPAR`** holds `{ delay remap_str line_len cr_flag }` for configuring line width and character translation on the virtual serial stream.

### Kermit Transfers via XWay48 Virtual Wire PTY (Linux & FreeBSD)
1. Launch XWay48 with `--terminal` (or inspect **`File → Preferences… → Serial / Wire I/O`** to copy the active virtual PTY path, e.g., `/dev/pts/4`).
2. Inside the emulated ROM, configure **`IOPAR`** (`{ baud parity recv_trans send_trans checksum xfer_mode }`) via `IO → SETUP`:
   - Port: **`wire`** (`-33 SF`)
   - Transfer format: **`binary`** (`-35 SF`) for exact binary objects, or **`ASCII`** (`-35 CF`) for editable source text (`TRANSIO` sets translation level `0..3`)
   - Baud: **`9600`**, Parity: **`none` (`0`)**, Checksum: **`3`** (16-bit CRC)
3. Start the ROM's built-in Kermit server via `IO → SERVER` (`Awaiting Server Command`), or trigger single-file transfers with `SEND` / `RECV`.
4. Connect from your host terminal using C-Kermit (or any Kermit client) pointed at XWay48's PTY:
   ```sh
   kermit
   set line /dev/pts/4
   set speed 9600
   set parity none
   set file type binary
   send MYPROG.HP
   get MYVAR
   finish
   ```
5. **Low-Level Virtual UART Commands:** `OPENIO`, `CLOSEIO`, `XMIT` (send string to host PTY), `SRECV` (read `n` bytes from host PTY), `BUFLEN`, `STIME`, `SBRK`, `PKT`.

### Virtual Expansion Cards (`port1` and `port2` Files)
XWay48 simulates the calculator's two expansion bays using ordinary binary image files (`port1` and `port2`) inside your active state directory (`~/.local/share/xway48/` on Linux/FreeBSD or `%LOCALAPPDATA%\xway48\` on Windows, and synced per ROM inside `states/<sx|gx>-<hash>/`).

- **Creating a Virtual RAM Card Image:**
  ```bash
  xway48-mkcard 128k ~/.local/share/xway48/port1
  ```
  Restart XWay48 (or cycle simulated power via `Right-Shift + ON` then `ON`) so the ROM mounts the new virtual card.
- **Mounting a Virtual Read-Only ROM Card (Application Library):**
  Copy any binary ROM card image to `port1` or `port2` and mark the host file **read-only** (`chmod 444 port1` on Linux/FreeBSD, or Read-Only attribute on Windows). XWay48 detects the read-only host permission and exposes the image to the Saturn bus as a write-protected ROM card.
- **Independent Virtual Port Storage (`:port:name`):**
  - Store an object or directory into virtual Port 1: `'MYDIR' RCL :1:MYDIR STO`
  - Recall or delete: `:1:MYDIR RCL`, `:1:MYDIR PURGE`
  - Full-RAM snapshot into virtual Port 1: `:1:FULLBAK ARCHIVE` and `:1:FULLBAK RESTORE`
- **Merging Virtual RAM into Main RAM:**
  - On an emulated HP 48SX ROM: `1 MERGE` (and `1 FREE` to unmerge).
  - On an emulated HP 48GX ROM: `1 MERGE1` (and `1 FREE1` to unmerge).
- **Virtual Libraries:** List mounted libraries with `LIBS`, bind a library to the current directory (or `HOME`) with `lib_id ATTACH`, detach with `lib_id DETACH`, and inspect objects inside a virtual port with `port PVARS` (e.g., `1 PVARS`).

![Virtual Serial IOPAR Configuration and Port 0 PVARS](User%20Guide%20Generated%20Pictures/ch25_io_iopar_ports.png)
*Figure 25.1 — Emulated `IOPAR` configuration (`9600` baud, parity `0`, CRC `3`) and `0 PVARS` inspection.*

---

# Part 3 — Emulated HP 48SX ROM Specifics

## 26. HP 48SX ROM Profile, Classic Softkey Workflows and Virtual Flat Ports

When XWay48 boots an **HP 48S / 48SX ROM image** (such as `sxrom-j` Rev J), the emulator switches automatically to the classic HP 48SX bezel layout (Orange Left-Shift `◀`, Blue Right-Shift `▶`), 256 KB ROM bus mapping, 32 KB base User RAM, and flat 128 KB expansion slots.

### Emulated HP 48SX Architecture Profile
- **Emulated CPU & Clock:** Saturn "Clarke" profile (~2 MHz hardware equivalent under XWay48's 200 Hz PI-DPLL throttle).
- **ROM & RAM:** `256 KB` ROM image, `32 KB` base User RAM (Port 0), plus up to `128 KB` per virtual card file (`port1` and `port2`).
- **Faceplate Color Coding:** Left-Shift (`◀`, PC `[` or `Left Ctrl`) selects **Orange** legends; Right-Shift (`▶`, PC `]` or `Right Ctrl`) selects **Blue** legends.
- **Physical-to-Virtual ROM Dump Range:** When dumping an authentic HP 48SX ROM into XWay48 using `romdump/ROMDump`, use `#0h #7FFF0h ROMDump`.

### Classic Direct Softkey Menu Workflows (Zero Pop-Up Forms)
Unlike the later 48GX ROM, the HP 48SX ROM drives every built-in application directly through **stack + 6-key softkey menus** without modal dialog forms. Once learned, this workflow is exceptionally fast on both mouse and PC keyboard (`F1`–`F6` + `Tab`):

- **`PLOT` & `PLOTR` (`◀ PLOT`):**
  1. `PLOT` (`◀ 8`): `PLOTR` (A), `PTYPE` (B — `FUNC`, `CONIC`, `POLAR`, `PARAM`, `TRUTH`, `BAR`, `HIST`, `SCATR`), `STEQ`, `RCEQ`, `CAT`, `EQ+`.
  2. `PLOTR` Page 1: `ERASE`, `DRAW`, `AUTO`, `XRNG`, `YRNG`, `INDEP`.
  3. `PLOTR` Page 2 (`NXT`): `DEPND`, `RES`, `AXES`, `CENTR`, `SCALE`, `RESET`.
  4. *XWay48 Navigation Note:* `PLOTR` on `sxrom-j` spans **3 pages** (`Page 1 → NXT → Page 2 → NXT → Page 3`). After resetting `PPAR` on Page 2 (`RESET`), re-enter `PLOT → PLOTR` (or press `PREV`) to return reliably to Page 1 (`ERASE` / `AUTO` / `DRAW`).
- **`SOLVE` & `SOLVR` (`◀ SOLVE`):**
  - `STEQ` stores Level 1 into `EQ`; `SOLVR` opens the live variable softkeys directly; `CAT` opens the equation catalog; **`EQ+`** appends an additional equation onto `EQ` as a list so you can step through linked equations sequentially.
- **`STAT`, `MODES`, `TIME`, `IO`, `MEMORY`:**
  - All configuration options live directly on softkeys (e.g., `MODES` → `STD`/`FIX`/`SCI`/`ENG`, `DEG`/`RAD`/`GRAD`, `FM ,`, `CLK`, `BEEP`).
- **`REVIEW` (`◀ REVIEW`):**
  - Displays a compact snapshot of the active menu's variables or flag settings directly in the status area (e.g., inside `VAR`, `PLOTR`, or `MODES`).

![HP 48SX Classic MODES Softkey Menu and 32 KB Base RAM](User%20Guide%20Generated%20Pictures/ch26_sx_modes_version.png)
*Figure 26.1 — HP 48SX ROM (`sxrom-j`): classic direct `MODES` softkey bar and `32 KB` base User RAM (`MEM`).*

### Virtual Flat Port 1 and Port 2 Model (`sxrom-j`)
On an emulated HP 48SX ROM, both virtual expansion files (`port1` and `port2`) are addressed as **flat, unbanked 32 KB or 128 KB cards** (`xway48-mkcard 128k port1` / `port2`):
- **Merge either or both virtual RAM cards** directly into User Memory using `1 MERGE` and `2 MERGE` (up to `32 + 128 + 128 = 288 KB` total contiguous RAM!).
- **Unmerge** back into independent backup ports with `1 FREE` / `2 FREE` (requires enough free User RAM to vacate the port).
- **Optional Virtual Application ROM Cards:** The HP 48SX ROM does **not** include the built-in Equation Library found in the 48GX ROM. In XWay48, if you own a ROM image of an application card (such as the HP 82211A Equation Library Card, which also featured a Periodic Table), save it as `port1` or `port2` and mark it read-only (`chmod 444`), then cycle power (`Right-Shift + ON`, then `ON`) and open `LIBRARY` (`▶ 2`) to launch it.

### 2D-Only Graphics and Compatibility Notes
- **2D Plot Engine Only:** The HP 48SX ROM supports all six 2D plot modes (`FUNCTION`, `CONIC`, `POLAR`, `PARAMETRIC`, `TRUTH`, statistical `BAR`/`HISTOGRAM`/`SCATTER`), including high-speed `TRUTH` contour regions when `RES` is set to a binary pixel step such as `#2d`, but has **no built-in 3D wireframe/surface engine**.
- **SX → GX Program Portability:** Standard User RPL programs written on an emulated HP 48SX ROM run on an emulated HP 48GX ROM with virtually zero changes, except:
  - Avoid hardcoded SX `MENU` numbers where GX reordered submenus (see [Appendix C](#30-appendix-c-built-in-menu-numbers-emulated-diagnostics-and-common-errors)).
  - Low-level `SYSEVAL` addresses differ completely between `sxrom-j` and `gxrom-r` — never run SX `SYSEVAL` binaries on a GX ROM!
  - Port merge commands are `MERGE`/`FREE` on SX vs `MERGE1`/`FREE1` on GX.

---

# Part 4 — Emulated HP 48GX ROM Specifics

## 27. HP 48GX ROM Profile, Input Forms, 3D Graphics, Equation Library, Advanced Math and Virtual Banked Port 2

When XWay48 boots an **HP 48G / 48GX ROM image** (such as `gxrom-r` Rev R), the emulator activates the HP 48GX bezel layout (Purple Left-Shift `◀`, Green Right-Shift `▶`), 512 KB ROM mapping, 128 KB base User RAM, and virtual bank-switched Port 2 controller.

### Emulated HP 48GX Architecture Profile
- **Emulated CPU & Clock:** Saturn "Yorke" profile (~4 MHz hardware equivalent — roughly 2× faster than 48SX under XWay48's 200 Hz PI-DPLL throttle, or unlimited with CPU throttle unchecked in `File → Preferences…`).
- **ROM & RAM:** `512 KB` ROM image, `128 KB` base User RAM (Port 0), mergeable `128 KB` virtual Port 1, and bank-switched virtual Port 2 supporting **up to 4 MB** (32 independent 128 KB banks, addressed as Ports `2` through `33`).
- **Faceplate Color Coding:** Left-Shift (`◀`, PC `[` or `Left Ctrl`) selects **Purple** legends; Right-Shift (`▶`, PC `]` or `Right Ctrl`) selects **Green** legends.
- **Physical-to-Virtual ROM Dump Range:** When dumping an authentic HP 48GX ROM into XWay48, use `#0h #FFFF0h ROMDump`.

### Input Forms, Choose Lists and Interactive Browsers
The HP 48GX ROM layers structured full-screen UI dialogs over its classic RPN engine (classic softkey menus remain available via Left-Shift `◀` or commands like `SOLVR`):
- **Input Forms (`SOLVE`, `PLOT`, `STAT`, `MODES`, `TIME`, `I/O`):** Navigate fields with arrow keys, press `EDIT` to type a value, `CHOOS` to open a drop-down selector, `CHK` to toggle checkboxes, `RESET` to restore defaults, `CANCEL` (`ON`) to discard, or `OK` (`ENTER`) to accept.
- **Variable Browser (`MEMORY`):** Browse directories visually, inspect variable sizes, and `COPY`, `MOVE`, `EDIT`, `RCL`, `NEW`, or `PURGE` variables without typing paths.
- **Flag Browser (`MODES → FLAG`):** Scroll through system flags `-1..-64` with human-readable descriptions and toggle them directly via `CHK`.
- **Character Browser (`CHARS`, `▶ MTH`):** Visual table of all 256 HP 48 characters (`ECHO` inserts into command line, `ECHO1` inserts one character and exits).
- **Native UI Commands for User RPL Programs:**
  - `CHOOSE`: `( "Title" { items } initial_pos → item 1 | 0 )` — displays a native scrollable selection popup!
  - `INFORM`: `( "Title" { fields } format { reset } { init } → { values } 1 | 0 )` — builds multi-field native dialog forms!
  - `MSGBOX`: `( "Text" → )` — pops up a framed message dialog waiting for `OK`.
  - `NOVAL`: placeholder sentinel for blank fields inside `INFORM`.

| Native `PLOT` Input Form (`▶ 8`) | Native `CALCULATOR MODES` Form (`▶ CST`) |
| :---: | :---: |
| ![HP 48GX Native PLOT Input Form](User%20Guide%20Generated%20Pictures/ch27_gx_input_form_plot.png) | ![HP 48GX Native MODES Input Form](User%20Guide%20Generated%20Pictures/ch27_gx_modes_form.png) |

| Native `SYSTEM FLAGS` Browser (`MODES → FLAG`) | Native `CHARS` 256-Character Browser (`▶ PRG`) |
| :---: | :---: |
| ![HP 48GX System Flags Browser](User%20Guide%20Generated%20Pictures/ch27_gx_flag_browser.png) | ![HP 48GX CHARS Browser](User%20Guide%20Generated%20Pictures/ch27_gx_chars_browser.png) |

| User RPL `CHOOSE` Selection Dialog | User RPL `MSGBOX` Message Dialog |
| :---: | :---: |
| ![HP 48GX Native CHOOSE Popup](User%20Guide%20Generated%20Pictures/ch27_gx_choose_dialog.png) | ![HP 48GX Native MSGBOX Popup](User%20Guide%20Generated%20Pictures/ch27_gx_msgbox_dialog.png) |

### 3D Surface and Vector-Field Plotting (`VPAR`)
The HP 48GX ROM adds **six 2-variable 3D / field plot engines** controlled by the 13-element reserved variable **`VPAR`** (`{ Xleft Xright Ynear Yfar Zlow Zhigh Xmin Xmax Ymin Ymax Xeye Yeye Zeye }`) and grid density parameters (`XSTEP`/`YSTEP` via `NUMX`/`NUMY` or `VPAR` menu), alongside **`ZPAR`** (zoom parameters):

| 3D / Field Plot Type | Mathematical Form | Visual Rendering |
| :--- | :--- | :--- |
| **`WIREFRAME`** | z = f(x, y) | Perspective 3D hidden-line mesh viewed from camera `EYEPT = (Xeye, Yeye, Zeye)` |
| **`YSLICE`** | z = f(x, y) | Animated sequential cross-sections slicing along the Y axis |
| **`PCONTOUR`** | z = f(x, y) | Pseudo-contour top-down elevation bands shaded by height z |
| **`GRIDMAP`** | Complex w = f(z) | Conformal mapping of an (x, y) coordinate grid into the complex plane |
| **`PARSURFACE`** | Parametric S(u, v) = [x, y, z] | 3D parametric surface mesh (spheres, tori, helicoids) |
| **`SLOPEFIELD`** | ODE y′ = f(x, y) | 2D tangent direction-field arrows showing differential equation trajectories |

**Worked Example — 3D Hyperbolic Paraboloid Saddle (`WIREFRAME`) in XWay48 (HP 48GX ROM):**
1. Switch to `RAD` mode.
2. Store `'(X^2-Y^2)/2'` in `EQ` (`STEQ`) and select `WIREFRAME` (or open `▶ PLOT` and set **Type** to `Wireframe`).
3. Press `ERASE` then `DRAW` (tip: uncheck *Throttle CPU* in `File → Preferences…` for near-instant 3D mesh generation!).

| Stage 1: GX `PLOT` Form Configured for `Wireframe` | Stage 2: Rendered 3D Saddle `'(X^2-Y^2)/2'` |
| :---: | :---: |
| ![HP 48GX 3D Stage 1 Form](User%20Guide%20Generated%20Pictures/ch27_gx_3d_step1_form.png) | ![HP 48GX 3D Stage 2 Saddle Wireframe](User%20Guide%20Generated%20Pictures/ch27_gx_3d_step2_saddle.png) |

| `PCONTOUR` Pseudo-Contours (`'SIN(X)*COS(Y)'`) | `SLOPEFIELD` ODE Direction Field (`'-X/Y'`) |
| :---: | :---: |
| ![HP 48GX PCONTOUR Plot](User%20Guide%20Generated%20Pictures/ch27_gx_3d_pcontour.png) | ![HP 48GX SLOPEFIELD Plot](User%20Guide%20Generated%20Pictures/ch27_gx_3d_slopefield.png) |

### Built-In Equation Library, Constants Library and Minehunt (`▶ EQ LIB`)
Unlike the 48SX (which required a separate ROM card), the HP 48GX ROM builds the **Equation Library** directly into ROM (`▶ 3` / **`EQNLIB`**):
- **300+ Engineering & Physics Equations** grouped across 15 domains (Columns & Beams, Electricity, Fluids, Forces & Energy, Gases, Heat Transfer, Magnetism, Motion, Optics, Oscillations, Plane Geometry, Solid Geometry, Solid State Devices, Stress Analysis, Waves) with variable descriptions (`VARS`), schematic diagrams (`PIC`), SI/English unit switching, and `SOLV` (plus helper functions `DARCY`, `FANNING`, `F0λ`, `SIDENS`, `WSLOG`).
- **Multiple-Equation Solver (`MSOLVR` / `MINIT`):** Solves coupled systems of equations automatically across shared variables (`MITM`, `MROOT`, `MUSER`, `MCALC`, `SOLVEQN`).
- **Constants Library (`CONLIB` / `CONST`):** Built-in physical constants (`c`, `h`, `k`, `e`, `G`, `NA`, `ε0`, `μ0`, `g`, etc.) with exact SI or English units ready to push directly onto the stack.
- **Minehunt (`MINEHUNT`):** Classic built-in grid puzzle game included in the HP 48GX ROM (`MHpar`, `Nmines`).

| Stage 1: `EQNLIB` 15-Domain Chooser (`▶ 3 → A`) | Stage 2: Built-In Equation View (`SOLV`/`VARS`/`PIC`/`→STK`) |
| :---: | :---: |
| ![HP 48GX Equation Library Domains](User%20Guide%20Generated%20Pictures/ch27_gx_eqnlib_step1_domains.png) | ![HP 48GX Equation Library Equation View](User%20Guide%20Generated%20Pictures/ch27_gx_eqnlib_step2_ohmslaw.png) |

### Specialized Solvers (`◀ SOLVE`)
Pressing `◀ SOLVE` (`◀ 7`) on an HP 48GX ROM presents **five dedicated solver applications**:
1. **Solve Equation:** Input-form wrapper around HP Solve (`ROOT` / `SOLVR`).
2. **Solve Diff Eq (`DIFFEQ` / `RKF`):** Solves first-order, higher-order, vector-valued, and **stiff** initial-value ordinary differential equations y′ = f(t, y) using adaptive Runge-Kutta-Fehlberg (`RKF`, `RKFSTEP`, `RKFERR`) or Rosenbrock (`RRK`, `RRKSTEP`, `RSBERR`), and plots solutions or 2D **phase-plane** trajectories directly!
3. **Solve Poly (`PROOT`, `PCOEF`, `PEVAL`):** Finds **all real and complex roots** of a polynomial from its coefficient vector `[ a_n ... a_1 a_0 ]`:
   - `[ 1 -3 2 ] PROOT` → `[ 1 2 ]`
   - `[ 1 0 1 ] PROOT` → `[ (0,-1) (0,1) ]`
   - `PCOEF` reconstructs polynomial coefficients from roots; `PEVAL` evaluates via Horner's method.
4. **Solve Lin Sys (`SOLVE LIN`):** Guided MatrixWriter form solving A · X = B (including overdetermined least-squares via `LSQ`).
5. **Solve Finance (`TVM`):** Interactive Time Value of Money solver (`N`, `I%YR`, `PV`, `PMT`, `FV`, `P/YR`, `END`/`BEG` mode) with built-in **`AMORT`** amortization schedules (`Principal`, `Interest`, `Remaining Balance`).

| Stage 1: `TVM` Finance Solver Menu (`12 P/YR`, `END`) | Stage 2: 30-Year 6% \$200,000 Mortgage Solved (`PMT: -1199.10`) |
| :---: | :---: |
| ![HP 48GX TVM Stage 1](User%20Guide%20Generated%20Pictures/ch27_gx_tvm_step1_menu.png) | ![HP 48GX TVM Stage 2 Solved](User%20Guide%20Generated%20Pictures/ch27_gx_tvm_step2_solved.png) |

### Advanced Linear Algebra and Fast Fourier Transform (`MTH → MATR` & `FFT`)
The HP 48GX ROM expands the matrix engine with numerical linear algebra routines and spectral transforms:

| Command | Input → Output | Mathematical Function |
| :--- | :--- | :--- |
| **`EGV` / `EGVL`** | `A → V [λ]` / `A → [λ]` | Eigenvectors and eigenvalues (real or complex) |
| **`LU`** | `A → L U P` | Crout LU factorization with permutation matrix |
| **`QR` / `LQ`** | `A → Q R P` / `A → L Q P` | Orthogonal-triangular decompositions |
| **`SVD` / `SVL`** | `A → U V [σ]` / `A → [σ]` | Singular Value Decomposition & singular values |
| **`LSQ`** | `B A → X` | Minimum-norm least-squares solution to A · X ≈ B |
| **`RANK` / `COND`** | `A → r` / `A → κ` | Numerical rank and 1-norm condition number |
| **`TRACE` / `SCHUR`** | `A → tr(A)` / `A → Q T` | Matrix trace and Schur decomposition |
| **`RREF`** | `A → R` | Reduced Row Echelon Form (Gauss-Jordan elimination) |
| **`RSWP` / `RCI` / `RCIJ`** | Row ops on `A` | Elementary row swap, row scale, row linear combination |
| **`CSWP` / `ROW+` / `ROW-` / `COL+` / `COL-`** | Structure ops | Insert, remove, or swap rows and columns |
| **`FFT` / `IFFT`** | `[ x_0 ... x_{N-1} ]` | Radix-2 Fast Fourier Transform & Inverse FFT (N = 2ᵏ, real or complex) |

![HP 48GX PROOT, Eigenvalues EGVL and FFT Results](User%20Guide%20Generated%20Pictures/ch27_gx_proot_egvl_fft.png)
*Figure 27.6 — Real & complex polynomial roots (`PROOT`), matrix eigenvalues (`EGVL`), and 4-point `FFT` (`[ 0 2 0 2 ]`).*

### Functional List Processing, Sequences and XMODEM
- **List Operators (GX Native):**
  - Arithmetic & functions broadcast directly over lists (`{ 1 2 3 } { 10 20 30 } +` → `{ 11 22 33 }`; `{ 0 30 90 } SIN` → `{ 0 .5 1 }`!).
  - **`SORT`** (fast native ascending sort), **`REVLIST`** (reverse list), **`ADD`** (element-wise addition / concatenation), **`ΣLIST`** (sum of elements), **`ΠLIST`** (product of elements), **`ΔLIST`** (adjacent differences).
  - **`SEQ`**: `( expr var start end step → list )` — generates a sequence list cleanly (e.g., `'X^2' 'X' 1 5 1 SEQ` → `{ 1 4 9 16 25 }`).
  - **`DOLIST` / `DOSUBS` / `STREAM`**: map a program across 1 or more lists, sliding sub-windows, or fold/reduce a list into a single result!
- **XMODEM Serial Transfer (`XSEND` / `XRECV`):** In addition to Kermit, the HP 48GX ROM supports faster 128-byte block **XMODEM** transfers over XWay48's virtual wire serial PTY (`--terminal`).

![HP 48GX Functional List Processing: SEQ, SORT, ADD and ΠLIST](User%20Guide%20Generated%20Pictures/ch27_gx_lists_seq_sort.png)
*Figure 27.7 — Native GX list engine: `SEQ`, ascending `SORT`, element-wise `ADD`, and `ΠLIST` (`6000`).*

### Virtual Bank-Switched Port 2 Expansion (Up to 4 MB across Ports `2`–`33`)
In an emulated HP 48GX ROM, XWay48 exposes the full bank-switched Port 2 controller:
- **Virtual Port 1 (`port1` file, max `128 KB`):** Supports both independent backups (`:1:NAME`) and merging into main User Memory via **`1 MERGE1`** (unmerge via **`1 FREE1`**), giving up to `256 KB` contiguous User RAM.
- **Virtual Port 2 (`port2` file, `128 KB` up to `4 MB`):** Addressed as up to **32 independent 128 KB banks** (`:2:NAME` through `:33:NAME`). Port 2 banks cannot be merged into main RAM, making them ideal for huge archives, multi-library collections, and programs (`PINIT` initializes unformatted virtual ports cleanly).
  ```bash
  # Create a 512 KB virtual Port 2 card (Ports 2, 3, 4, 5 in the HP 48GX ROM):
  xway48-mkcard 512k ~/.local/share/xway48/port2
  ```
  Restart XWay48 (or cycle simulated power), then run `PINIT` on the HP 48GX ROM to initialize all virtual banks!

![HP 48GX VERSION and 128 KB Base RAM MEM](User%20Guide%20Generated%20Pictures/ch27_gx_version_mem.png)
*Figure 27.8 — HP 48GX ROM (`gxrom-r`): `VERSION` (`"Version HP48-R"`) and `128 KB` base User RAM (`MEM`).*

---

# Part 5 — Reference Appendices

## 28. Appendix A: Emulated HP 48SX vs HP 48GX ROM Comparison Matrix

| Characteristic | Emulated HP 48SX ROM (`sxrom-j`) | Emulated HP 48GX ROM (`gxrom-r`) |
| :--- | :--- | :--- |
| **ROM Image Size** | `256 KB` | `512 KB` |
| **Base User RAM (Port 0)** | `32 KB` | `128 KB` |
| **Emulated CPU Speed (PLL)** | ~2 MHz (Clarke profile) | ~4 MHz (Yorke profile, ~2× faster) |
| **Shift Legend Colors** | Orange (`◀`) / Blue (`▶`) | Purple (`◀`) / Green (`▶`) |
| **Virtual Port 1 (`port1`)** | Flat `32 KB` or `128 KB` (`MERGE`/`FREE`) | Flat `128 KB` (`MERGE1`/`FREE1`) |
| **Virtual Port 2 (`port2`)** | Flat `32 KB` or `128 KB` (`MERGE`/`FREE`) | Bank-switched `128 KB` – `4 MB` (Ports `2..33`, `PINIT`) |
| **User Interface Style** | Direct 6-key softkey menus (`PLOTR`/`SOLVR`) | Input Forms (`INFORM`), `CHOOSE`, Browsers + softkeys |
| **2D Plot Types** | `FUNC`, `CONIC`, `POLAR`, `PARAM`, `TRUTH`, Stat | All SX 2D types + `DIFFEQ` (ODE & phase plane) |
| **3D Surface & Field Plots** | None | `WIREFRAME`, `YSLICE`, `PCONTOUR`, `GRIDMAP`, `PARSURFACE`, `SLOPEFIELD` (`VPAR`) |
| **Equation Library & Constants** | Optional virtual ROM card (`port1`/`port2`) | Built into ROM (`EQNLIB`, `CONLIB`, `CONST`, `MINEHUNT`) |
| **Solvers** | HP Solve (`EQ`, `EQ+`, `ROOT`) | HP Solve + `MSOLVR` + `PROOT` + `SOLVE LIN` + `TVM` + `DIFFEQ` |
| **Linear Algebra & Spectral** | `DET`, `INV`, `TRN`, `B A ÷`, `RSD` | All SX ops + `EGV`/`EGVL`, `LU`, `QR`, `LQ`, `SVD`, `LSQ`, `RREF`, `FFT`/`IFFT` |
| **Functional List Processing** | Manual loops (`FOR`/`START`) | Native list broadcast + `SORT`, `SEQ`, `DOLIST`, `DOSUBS`, `STREAM`, `ΣLIST`, `ΠLIST`, `ΔLIST` |
| **Serial Protocols (XWay48 PTY)** | Kermit + raw UART (`XMIT`/`SRECV`) | Kermit + **XMODEM** (`XSEND`/`XRECV`) + raw UART |
| **Physical ROM Dump Range** | `#0h #7FFF0h ROMDump` | `#0h #FFFF0h ROMDump` |

---

## 29. Appendix B: Essential System Flags Reference

System flags are numbered **`-1` through `-64`** (`-n SF` sets, `-n CF` clears, `-n FS?` tests). User flags are numbered **`1` through `64`**.

| Flag | When Clear (Default) | When Set (`SF`) |
| :---: | :--- | :--- |
| **`-1`** | General solutions (`s1`, `n1`) in symbolic solvers | Principal value only |
| **`-2`** | Symbolic constants (`π`, `e`, `i`) kept symbolic | Symbolic constants evaluate numerically |
| **`-3`** | Functions of symbolic constants kept symbolic | Functions of symbolic constants evaluate numerically |
| **`-5`..`-10`** | Binary integer wordsize bits (controlled via `STWS`) | — |
| **`-11`..`-12`** | Binary integer base (`DEC`/`HEX`/`OCT`/`BIN`) | — |
| **`-15`..`-16`** | Coordinate mode (`RECT` / `POLAR-CYLIN` / `SPHERE`) | — |
| **`-17`..`-18`** | Angle mode (`DEG` / `RAD` / `GRAD`) | — |
| **`-19`** | `→V2` / `R→C` creates complex number | Creates 2D vector |
| **`-20`** | Underflow returns `0` silently | Underflow raises error |
| **`-21`** | Overflow raises error | Overflow returns `±MAXR` (`±9.99999999999E499`) |
| **`-22`** | Infinite result (`/0`) raises error | Returns `±MAXR` |
| **`-28`** | Simultaneous plotting of equation lists off | Plots multiple equations simultaneously |
| **`-29`** | Draw coordinate axes on plots | Suppress axes |
| **`-31`** | Connect plotted curve points with segments | Plot individual dots only |
| **`-33`** | Print / I/O routed to simulated **IR** stream | Print / I/O routed to virtual **Wire Serial PTY** |
| **`-35`** | Kermit transfers use **ASCII** mode | Kermit transfers use **Binary** mode |
| **`-36`** | Kermit overwrites existing variables on receive | Renames received variables to avoid overwrite |
| **`-40`** | Status-bar clock hidden | **Show live real-time clock** on LCD status line |
| **`-41`** | 12-hour AM/PM clock format | **24-hour** clock format |
| **`-42`** | US date format (`MM.DDYYYY`) | **European date format (`DD.MMYYYY`)** |
| **`-43`** | Repeating alarms are rescheduled | Repeating alarms are deleted after firing |
| **`-44`** | Acknowledge alarms saved in list | Past alarms automatically deleted |
| **`-45`..`-50`** | Display format (`STD`/`FIX`/`SCI`/`ENG`) & digit count | — |
| **`-51`** | Decimal point is `.` (period) | Decimal mark is `,` (comma) |
| **`-52`** | Multi-line Level 1 display enabled | Single-line Level 1 display |
| **`-53`** | Show operator precedence parentheses only when needed | Show all explicit parentheses |
| **`-55`** | **`UNDO` / `LASTARG` enabled** | Disables Last-Stack (saves RAM) |
| **`-56`** | Audio beeper enabled on errors & alarms | Silences ROM error beeps |
| **`-60`** | Alpha requires `α α` to lock | Single `α` locks Alpha mode |
| **`-61`** | Standard `USR` toggle (`◀ USR`) | `USR` remains active for one key only |
| **`-62`** | Standard keyboard active | **User Keyboard (`USR`)** active |

---

## 30. Appendix C: Built-In Menu Numbers, Emulated Diagnostics and Common Errors

### Programmatic Menu Numbers (`n MENU`)
Pass a menu number to **`MENU`** inside a User RPL program to switch the bottom softkey bar automatically (`RCLMENU` reads the active menu number):

| Menu # | HP 48SX ROM Menu | HP 48GX ROM Menu |
| :---: | :--- | :--- |
| `0` | Custom Menu (`CST`) | Custom Menu (`CST`) |
| `2` | `VAR` (Current Directory) | `VAR` (Current Directory) |
| `3` | `MTH` | `MTH` |
| `4` | `MTH → VECTR` | `MTH → VECTR` |
| `5` | `MTH → MATR` | `MTH → MATR` |
| `6` | `MTH → LIST` | `MTH → LIST` |
| `7` | `MTH → HYP` | `MTH → HYP` |
| `8` | `MTH → REAL` | `MTH → REAL` |
| `9` | `MTH → BASE` | `MTH → BASE` |
| `10` | `MTH → PROB` | `MTH → PROB` |
| `11` | `MTH → FFT` | `MTH → FFT` |
| `12` | `MTH → CMPLX` | `MTH → CMPLX` |
| `13` | `MTH → CONST` | `MTH → CONST` |
| `28` | `PRG` | `PRG` |
| `60` | `MEMORY` | `MEMORY` |
| `64` | `MODES` | `MODES` |
| `72` | `PLOT` | `PLOT` |
| `73` | `SOLVE` | `SOLVE` |
| `76` | `STAT` | `STAT` |
| `81` | `PLOT → PLOTR` | `PLOT` (`PLOTR`) |
| `93` | `SOLVE → SOLVR` | `SOLVR` |

### Emulated ROM Self-Test & Diagnostic Combos in XWay48
- **`ON + E`** (Hold `Escape`, press `F5`, release both): Runs the ROM's built-in non-destructive hardware self-test (`IROM OK`, RAM check, virtual port check).
- **`ON + D`** (Hold `Escape`, press `F4`, release both): Enters the ROM's diagnostic test menu (display pixel patterns, keyboard matrix scan test, virtual RAM/port tests). Press `ON + C` (`File → Warm Reset`) to exit cleanly.
- **`ON + C`** (`File → Warm Reset`): Warm reboot of the Saturn core preserving User RAM.
- **`ON + A + F`** (`File → Cold Reset`): Full RAM clear (`Try to recover memory?` → press `F` for `NO`).

### Frequently Encountered ROM Error Messages

| Error Message | Cause & Fix |
| :--- | :--- |
| `Too Few Arguments` | Stack does not contain enough operands for the command |
| `Bad Argument Type` | Wrong object type on stack (e.g., string instead of real, or real instead of quoted `'NAME'`) |
| `Bad Argument Value` | Operand outside domain (e.g., negative factorial, `0` wordsize, invalid index) |
| `Inconsistent Units` | Attempted to add, subtract, or convert incompatible physical dimensions |
| `Invalid Dimension` | Matrix/vector sizes do not match for `+`, `-`, `*`, or `÷` |
| `Infinite Result` | Division by zero or pole (`TAN(90°)` in `DEG`, `0 INV`) |
| `Insufficient Memory` | Free RAM too low — run `CLEAR`, `MEM`, `PURGE` unused large objects, or attach a virtual `port1` RAM card |
| `Undefined Name` | Variable or library command not found in current directory path |
| `Directory Not Allowed` | Attempted to `PURGE` a non-empty directory (use `PGDIR` to remove directory + contents) |
| `Port Not Available` | Referenced virtual port (`1` or `2`) has no card image file or is uninitialized (`PINIT` on GX) |

---

## 31. Appendix D: Complete HP 48SX and HP 48GX Command Dictionary

Every command below is verified directly against the official **HP 48SX** (`sxrom-j`) and **HP 48GX** (`gxrom-r`) ROM command catalogs. Stack notation reads left-to-right from deeper levels down to Level 1: `( Level2 Level1 → Result )`. The **ROM** column specifies **`SX+GX`** (both ROMs), **`SX`** (HP 48SX ROM only), or **`GX`** (HP 48GX ROM only).

### 31.0 Reserved System Variables

| Variable | ROM | Purpose & Structure Inside the Emulated ROM |
| :--- | :---: | :--- |
| **`ALRMDAT`** | `SX+GX` | Temporary list holding alarm details during interactive alarm review/edit |
| **`CST`** | `SX+GX` | Custom Menu definition list displayed by pressing the `CST` key |
| **`der<name>`** | `SX+GX` | User-defined symbolic derivative program for user function `<name>` |
| **`EQ`** | `SX+GX` | Current equation, expression, program, or list used by `PLOT` and `SOLVE` |
| **`EXPR`** | `SX+GX` | Holds the active expression during EquationWriter / `SOLVE` evaluation |
| **`IOPAR`** | `SX+GX` | 6-element serial/Kermit parameter list `{ baud parity recv_tr send_tr cksm xfer }` |
| **`MHpar`** | `GX` | Saved state/configuration for the built-in `MINEHUNT` game |
| **`Mpar`** | `GX` | Multiple-Equation Solver (`MSOLVR`) configuration and variable state |
| **`Nmines`** | `GX` | Number of mines configured for `MINEHUNT` |
| **`n1, n2, ...`** | `SX+GX` | Arbitrary integer constants generated by general symbolic solutions (`ISOL`) |
| **`PICT`** | `SX+GX` | Active graphics canvas (`GROB`, default `131 × 64` pixels) |
| **`PPAR`** | `SX+GX` | 7-element 2D plot parameter list `{ (xmin,ymin) (xmax,ymax) indep res axes ptype depnd }` |
| **`PRTPAR`** | `SX+GX` | 4-element virtual printer list `{ delay remap_str line_len cr_flag }` |
| **`s1, s2, ...`** | `SX+GX` | Arbitrary sign constants (`±1`) generated by general symbolic solutions (`QUAD`/`ISOL`) |
| **`VPAR`** | `GX` | 13-element 3D plot volume and eye-point list for `WIREFRAME`/`YSLICE`/`PCONTOUR`/`PARSURFACE` |
| **`ZPAR`** | `GX` | Saved default zoom parameters for the GX `PLOT` zoom system |
| **`ΣDAT`** | `SX+GX` | Active statistical data matrix (rows = observations, columns = variables) |
| **`ΣPAR`** | `SX+GX` | 5-element statistical/regression list `{ xcol ycol intercept slope model }` |

---

### 31.1 Stack Manipulation and Recovery

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`CLEAR`** | `SX+GX` | `( ... → )` | Empties every level of the stack immediately |
| **`DEPTH`** | `SX+GX` | `( ... → ... n )` | Pushes the count `n` of objects currently on the stack |
| **`DROP`** | `SX+GX` | `( x → )` | Discards the object in Level 1 |
| **`DROP2`** | `SX+GX` | `( x y → )` | Discards Levels 1 and 2 |
| **`DROPN`** | `SX+GX` | `( x_n ... x_1 n → )` | Discards the top `n` objects above `n` (`3 DROPN`) |
| **`DUP`** | `SX+GX` | `( x → x x )` | Duplicates Level 1 (`5 DUP *` → `25`) |
| **`DUP2`** | `SX+GX` | `( x y → x y x y )` | Duplicates Levels 2 and 1 in order |
| **`DUPN`** | `SX+GX` | `( x_n ... x_1 n → x_n ... x_1 x_n ... x_1 )` | Duplicates the top `n` stack objects |
| **`LAST`** | `SX+GX` | `( → args... )` | Alias for `LASTARG`; restores argument(s) consumed by the prior command |
| **`LASTARG`** | `SX+GX` | `( → args... )` | Recalls last command inputs (requires flag `-55` clear) |
| **`OVER`** | `SX+GX` | `( x y → x y x )` | Copies Level 2 onto Level 1 |
| **`PICK`** | `SX+GX` | `( x_n ... x_1 n → x_n ... x_1 x_n )` | Copies Level `n` onto Level 1 (`3 PICK`) |
| **`ROLL`** | `SX+GX` | `( x_n ... x_1 n → x_{n-1} ... x_1 x_n )` | Moves Level `n` down to Level 1 (`4 ROLL`) |
| **`ROLLD`** | `SX+GX` | `( x_n ... x_1 n → x_1 x_n ... x_2 )` | Moves Level 1 up into Level `n` (`4 ROLLD`) |
| **`ROT`** | `SX+GX` | `( x y z → y z x )` | Rotates Level 3 down to Level 1 (equivalent to `3 ROLL`) |
| **`SWAP`** | `SX+GX` | `( x y → y x )` | Exchanges Levels 1 and 2 (`2 5 SWAP -` → `3`) |

---

### 31.2 Objects, Types, Strings and Conversions

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`BYTES`** | `SX+GX` | `( obj → #crc bytes )` | Computes 16-bit CRC checksum and exact byte size of `obj` |
| **`CHR`** | `SX+GX` | `( code → "c" )` | Converts character code `0..255` to 1-char string (`65 CHR` → `"A"`) |
| **`DTAG`** | `SX+GX` | `( :tag:obj → obj )` | Strips the tag from a tagged object |
| **`EQ→`** | `SX+GX` | `( 'A=B' → 'A' 'B' )` | Splits an equation into its left-hand and right-hand expressions |
| **`EVAL`** | `SX+GX` | `( obj → ... )` | Evaluates a variable name, runs a program, or simplifies an algebraic |
| **`GET`** | `SX+GX` | `( comp pos → elem )` | Reads element at 1-based index/coordinates from list or array (`{ 4 8 12 } 2 GET` → `8`) |
| **`GETI`** | `SX+GX` | `( comp pos → comp next_pos elem )` | Reads element and advances index (sets flag `-64` on wraparound) |
| **`HEAD`** | `GX` | `( list/str → first )` | Extracts the first element of a list or first character of a string |
| **`LIST→`** | `SX+GX` | `( { e_1 ... e_n } → e_1 ... e_n n )` | Unpacks a list onto the stack followed by its element count |
| **`→LIST`** | `SX+GX` | `( e_1 ... e_n n → { e_1 ... e_n } )` | Collects `n` stack items into a list (`10 20 2 →LIST` → `{ 10 20 }`) |
| **`NEWOB`** | `SX+GX` | `( obj → obj' )` | Forces creation of an independent copy of `obj` in RAM |
| **`NOVAL`** | `GX` | `( → NOVAL )` | Pushes the uninitialized placeholder sentinel used in `INFORM` dialogs |
| **`NUM`** | `SX+GX` | `( "c..." → code )` | Returns character code `0..255` of the first character (`"A" NUM` → `65`) |
| **`→NUM`** | `SX+GX` | `( obj → real/cmplx )` | Forces floating-point numeric evaluation (`'π' →NUM` → `3.14159265359`) |
| **`OBJ→`** | `SX+GX` | `( obj → parts... )` | Decomposes list, array, string, algebraic, complex, unit, or tagged object |
| **`POS`** | `SX+GX` | `( comp target → idx )` | Returns 1-based position of `target` in list or substring in string (`0` if absent) |
| **`PUT`** | `SX+GX` | `( comp pos val → comp' )` | Replaces element at `pos` in a list or array (`{ 1 2 3 } 2 99 PUT` → `{ 1 99 3 }`) |
| **`PUTI`** | `SX+GX` | `( comp pos val → comp' next_pos )` | Replaces element at `pos` and increments index (sets flag `-64` on wrap) |
| **`→Q`** | `SX+GX` | `( x → 'p/q' )` | Converts real `x` to closest rational fraction matching display precision (`.375 →Q` → `'3/8'`) |
| **`→Qπ`** | `SX+GX` | `( x → 'p/q*π' )` | Expresses real `x` as a rational multiple of `π` when close (`1.0471975512 →Qπ` → `'1/3*π'`) |
| **`REPL`** | `SX+GX` | `( comp pos sub → comp' )` | Overwrites a slice of a string, list, array, or `GROB` starting at `pos` |
| **`SIZE`** | `SX+GX` | `( obj → n / { r c } )` | Returns character length (string), count (list), `{ r c }` (array), or `#w #h` (`GROB`) |
| **`STR→`** | `SX+GX` | `( "str" → obj... )` | Parses and evaluates a string as if typed in the command line (`"3 4 +" STR→` → `7`) |
| **`→STR`** | `SX+GX` | `( obj → "str" )` | Converts any stack object to its printable string representation |
| **`SUB`** | `SX+GX` | `( comp start end → slice )` | Extracts substring, sublist, subarray, or sub-`GROB` (`"XWay48" 5 6 SUB` → `"48"`) |
| **`→TAG`** | `SX+GX` | `( obj "tag" → :tag:obj )` | Attaches label `"tag"` to `obj` (`12 "V" →TAG` → `:V: 12`) |
| **`TAIL`** | `GX` | `( list/str → rest )` | Returns a list or string with its first element/character removed |
| **`TYPE`** | `SX+GX` | `( obj → code )` | Returns numeric type ID `0..17` (see [Section 9](#9-object-types-and-emulated-memory-architecture)) |
| **`VTYPE`** | `SX+GX` | `( 'name' → code )` | Returns type ID of variable `'name'` without recalling its contents (`-1` if undefined) |

---

### 31.3 Variables, Directories and Virtual Memory Ports

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`ARCHIVE`** | `SX+GX` | `( :port:name → )` | Saves entire `HOME` directory tree as a single backup object in virtual port `0/1/2` |
| **`ATTACH`** | `SX+GX` | `( lib_id → )` | Attaches a mounted library to the current directory (or `HOME`) |
| **`CLTEACH`** | `GX` | `( → )` | Purges the sample `EXAMPLES` directory created by `TEACH` |
| **`CLUSR`** | `SX+GX` | `( → )` | Alias for `CLVAR`; purges all non-directory variables in the current directory |
| **`CLVAR`** | `SX+GX` | `( → )` | Purges all non-directory variables in the current directory |
| **`CRDIR`** | `SX+GX` | `( 'dir' → )` | Creates a new empty subdirectory inside the current directory |
| **`DECR`** | `SX+GX` | `( 'var' → val-1 )` | Decrements real variable `'var'` by 1 in place and returns its new value |
| **`DEFINE`** | `SX+GX` | `( 'f(x)=expr' → )` | Creates a user-defined function or variable directly from an equation |
| **`DETACH`** | `SX+GX` | `( lib_id → )` | Detaches a library from the current directory |
| **`FREE`** | `SX` | `( port → )` | Unmerges a merged virtual RAM card (`1` or `2`) back to independent port memory |
| **`FREE1`** | `GX` | `( 1 → )` | Unmerges merged virtual Port 1 RAM back to independent Port 1 storage |
| **`HOME`** | `SX+GX` | `( → )` | Switches active directory immediately to root `HOME` |
| **`INCR`** | `SX+GX` | `( 'var' → val+1 )` | Increments real variable `'var'` by 1 in place and returns its new value |
| **`LIBEVAL`** | `GX` | `( #xlib → ... )` | Executes a library XLIB routine by its binary library/command ID |
| **`LIBS`** | `SX+GX` | `( → { title id port ... } )` | Lists all ROM and RAM libraries detected in virtual ports `0`, `1`, and `2..33` |
| **`MEM`** | `SX+GX` | `( → bytes )` | Runs garbage collection and returns free bytes in main User RAM |
| **`MERGE`** | `SX` | `( port → )` | Merges virtual RAM card (`1` or `2`) into main contiguous User RAM |
| **`MERGE1`** | `GX` | `( 1 → )` | Merges virtual Port 1 RAM card (`128 KB`) into main contiguous User RAM |
| **`ORDER`** | `SX+GX` | `( { names } → )` | Moves listed variables to the front of the `VAR` softkey menu in the given order |
| **`PATH`** | `SX+GX` | `( → { HOME ... } )` | Pushes the full path list of the current directory |
| **`PGDIR`** | `SX+GX` | `( 'dir' → )` | Recursively deletes directory `'dir'` and every variable/subdirectory inside it |
| **`PINIT`** | `GX` | `( → )` | Initializes newly attached unformatted virtual RAM card banks (`port1`/`port2`) |
| **`PURGE`** | `SX+GX` | `( 'name' / { names } → )` | Deletes one variable, a list of variables, an empty directory, or a port backup `:1:BAK` |
| **`PVARS`** | `SX+GX` | `( port → { vars } free )` | Lists all backup/library objects in virtual `port` plus remaining free bytes |
| **`RCL`** | `SX+GX` | `( 'name' / :p:name → obj )` | Recalls raw contents of a variable or port object without executing it |
| **`RESTORE`** | `SX+GX` | `( :port:name → )` | Restores a full-memory `ARCHIVE` backup back into `HOME` (replaces current RAM!) |
| **`SCONJ`** | `SX+GX` | `( 'var' → )` | Replaces complex variable `'var'` in place with its complex conjugate |
| **`SINV`** | `SX+GX` | `( 'var' → )` | Replaces numeric/matrix variable `'var'` in place with its reciprocal/inverse |
| **`SNEG`** | `SX+GX` | `( 'var' → )` | Negates numeric/algebraic variable `'var'` in place |
| **`STO`** | `SX+GX` | `( obj 'name' → )` | Stores `obj` into variable `'name'` (or virtual port `:1:NAME`) |
| **`STO+`** | `SX+GX` | `( x 'var' → )` | Adds `x` to `'var'` in place (`'var' x STO+` also accepted) |
| **`STO-`** | `SX+GX` | `( x 'var' → )` | Subtracts `x` from `'var'` in place |
| **`STO*`** | `SX+GX` | `( x 'var' → )` | Multiplies `'var'` by `x` in place |
| **`STO/`** | `SX+GX` | `( x 'var' → )` | Divides `'var'` by `x` in place |
| **`SYSEVAL`** | `SX+GX` | `( #addr → ... )` | Calls an internal ROM entry point by hex address (**model-specific**, advanced use only) |
| **`TEACH`** | `GX` | `( → )` | Installs the built-in `EXAMPLES` tutorial directory inside `HOME` |
| **`TVARS`** | `SX+GX` | `( type → { names } )` | Lists variables in current directory matching `TYPE` code (`8 TVARS` lists programs) |
| **`UPDIR`** | `SX+GX` | `( → )` | Moves up one level to the parent directory |
| **`VARS`** | `SX+GX` | `( → { names } )` | Returns a list of all variable and subdirectory names in the current directory |

---

### 31.4 Real Arithmetic, Transcendentals, Angles and Display Modes

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`+`, `-`, `*`, `/`** | `SX+GX` | `( x y → res )` | Four arithmetic operations on reals, complexes, arrays, units, binary ints, and algebraics |
| **`^`** | `SX+GX` | `( y x → y^x )` | Exponentiation (`2 10 ^` → `1024`) |
| **`√`** | `SX+GX` | `( x → √x )` | Square root (returns complex result for negative reals) |
| **`SQ`** | `SX+GX` | `( x → x² )` | Square (`7 SQ` → `49`) |
| **`INV`** | `SX+GX` | `( x → 1/x )` | Reciprocal of number, algebraic, unit, or inverse of square matrix |
| **`NEG`** | `SX+GX` | `( x → -x )` | Arithmetic negation |
| **`ABS`** | `SX+GX` | `( x → |x| )` | Absolute value (real), modulus (complex), Euclidean norm (vector), Frobenius norm (matrix) |
| **`SIGN`** | `SX+GX` | `( x → sgn )` | Returns `-1`, `0`, or `+1` for reals; unit phasor z / |z| for complex |
| **`IP` / `FP`** | `SX+GX` | `( x → int / frac )` | Integer part (`-3.7 IP` → `-3`) and fractional part (`-3.7 FP` → `-.7`) |
| **`FLOOR` / `CEIL`** | `SX+GX` | `( x → n )` | Greatest integer ≤ x (`-3.2 FLOOR` → `-4`); least integer ≥ x (`3.2 CEIL` → `4`) |
| **`RND` / `TRNC`** | `SX+GX` | `( x n → x' )` | Round or truncate `x` to `n` decimal places (`n >= 0`) or `|n|` significant digits (`n < 0`) |
| **`MOD`** | `SX+GX` | `( x y → rem )` | Modulo remainder with sign of `y` (`17 5 MOD` → `2`) |
| **`MIN` / `MAX`** | `SX+GX` | `( x y → m )` | Lesser or greater of two reals or compatible unit objects |
| **`MANT` / `XPON`** | `SX+GX` | `( x → m / e )` | Mantissa (`1..9.999...`) and base-10 exponent (`1234 XPON` → `3`) |
| **`XROOT`** | `SX+GX` | `( y x → y^(1/x) )` | Real `x`-th root of `y` (`64 3 XROOT` → `4`) |
| **`EXP` / `LN`** | `SX+GX` | `( x → e^x / ln(x) )` | Natural exponential and natural logarithm |
| **`EXPM` / `LNP1`** | `SX+GX` | `( x → e^x-1 / ln(1+x) )` | High-precision forms avoiding cancellation error when `|x| << 1` |
| **`ALOG` / `LOG`** | `SX+GX` | `( x → 10^x / log10(x) )` | Base-10 antilogarithm and common logarithm |
| **`SIN`, `COS`, `TAN`** | `SX+GX` | `( θ → y )` | Trigonometric functions in active `DEG`/`RAD`/`GRAD` angle mode |
| **`ASIN`, `ACOS`, `ATAN`** | `SX+GX` | `( y → θ )` | Inverse trigonometric functions |
| **`SINH`, `COSH`, `TANH`** | `SX+GX` | `( x → y )` | Hyperbolic functions |
| **`ASINH`, `ACOSH`, `ATANH`** | `SX+GX` | `( y → x )` | Inverse hyperbolic functions |
| **`D→R` / `R→D`** | `SX+GX` | `( deg → rad )` / `( rad → deg )` | Converts angles between degrees and radians (`180 D→R` → `3.14159265359`) |
| **`→HMS` / `HMS→`** | `SX+GX` | `( dec → h.ms )` / `( h.ms → dec )` | Converts decimal hours/degrees to and from `HH.MMSS` format |
| **`HMS+` / `HMS-`** | `SX+GX` | `( t1 t2 → t )` | Adds or subtracts two values in `HH.MMSS` sexagesimal format |
| **`%` / `%CH` / `%T`** | `SX+GX` | `( x y → p )` | `x y %` = x · y / 100; `%CH` = 100(y − x) / x; `%T` = 100y / x |
| **`DEG` / `RAD` / `GRAD`** | `SX+GX` | `( → )` | Selects degrees (360), radians (2π), or gradians (400) angle mode |
| **`STD` / `FIX` / `SCI` / `ENG`** | `SX+GX` | `( → )` or `( n → )` | Selects Standard, Fixed (`n`), Scientific (`n`), or Engineering (`n`) display format |
| **`π`, `e`, `i`, `MAXR`, `MINR`** | `SX+GX` | `( → const )` | Built-in symbolic/numeric constants (π, e, √(−1), 9.99999999999 × 10⁴⁹⁹, 10⁻⁴⁹⁹) |

---

### 31.5 Complex Numbers, 2D / 3D Vectors and Spectral Transforms

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`R→C`** | `SX+GX` | `( x y → (x,y) )` | Assembles complex number from real and imaginary parts (or 2D vector if flag `-19` set) |
| **`C→R`** | `SX+GX` | `( (x,y) → x y )` | Splits complex number into real part (Level 2) and imaginary part (Level 1) |
| **`RE` / `IM`** | `SX+GX` | `( z → x / y )` | Extracts real part or imaginary part of a complex number or complex array |
| **`ARG`** | `SX+GX` | `( (x,y) → θ )` | Phase angle of a complex number in active angle mode (`(0,1) ARG` in `DEG` → `90`) |
| **`CONJ`** | `SX+GX` | `( z → z* )` | Complex conjugate of a complex scalar, array, or algebraic |
| **`RECT` / `POLAR`** | `SX+GX` | `( → )` | Selects Rectangular or Polar/Cylindrical coordinate display mode |
| **`CYLIN` / `SPHERE`** | `SX+GX` | `( → )` | Selects 3D Cylindrical `[ r ∠θ z ]` or Spherical `[ ρ ∠θ ∠φ ]` vector display mode |
| **`→V2` / `→V3`** | `SX+GX` | `( x y [z] → [ ... ] )` | Packs 2 or 3 real components into a 2D or 3D vector |
| **`V→`** | `SX+GX` | `( [ ... ] → x y [z] )` | Unpacks 2D or 3D vector (or complex number) into scalar components |
| **`DOT`** | `SX+GX` | `( u v → s )` | Inner (dot) product of two vectors of equal length |
| **`CROSS`** | `SX+GX` | `( u v → w )` | 3D cross product of two 3-element (or 2-element) vectors |
| **`FFT` / `IFFT`** | `GX` | `( vec → spec )` | Radix-2 Fast Fourier Transform & Inverse FFT on length-2ᵏ real or complex arrays |

---

### 31.6 Matrices and Linear Algebra

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`ARRY→`** | `SX+GX` | `( A → e_1 ... e_k { dims } )` | Unpacks all array elements onto stack followed by its dimension list |
| **`→ARRY`** | `SX+GX` | `( e_1 ... e_k { dims } → A )` | Builds a vector or matrix from `k` elements and `{ rows cols }` |
| **`AXL`** | `GX` | `( array ↔ list )` | Converts between a nested list `{ { 1 2 } { 3 4 } }` and a matrix `[[ 1 2 ] [ 3 4 ]]` |
| **`CON`** | `SX+GX` | `( { r c } x → M )` | Builds an array of shape `{ r c }` filled with constant `x` |
| **`IDN`** | `SX+GX` | `( n / A → I_n )` | Creates an n × n identity matrix (or same size as square matrix `A`) |
| **`RANM`** | `GX` | `( { r c } → M )` | Creates a random integer matrix (`-9..9`) of shape `{ r c }` |
| **`RDM`** | `SX+GX` | `( A { r c } → B )` | Redimensions array `A` to `{ r c }` (padding with `0` or truncating) |
| **`TRN`** | `SX+GX` | `( A → Aᴴ )` | Matrix transpose (conjugate/Hermitian transpose for complex matrices) |
| **`DET`** | `SX+GX` | `( A → d )` | Determinant of a square real or complex matrix |
| **`TRACE`** | `GX` | `( A → tr )` | Sum of main-diagonal elements of square matrix `A` |
| **`RNRM` / `CNRM`** | `SX+GX` | `( A → norm )` | Row norm (∞-norm) and column norm (1-norm) |
| **`SNRM` / `SRAD`** | `GX` | `( A → norm / ρ )` | Spectral norm (largest singular value) and spectral radius (largest |λ|) |
| **`RSD`** | `SX+GX` | `( B A X → B-A·X )` | Computes residual with extended 15-digit internal accumulation |
| **`COND` / `RANK`** | `GX` | `( A → κ / r )` | 1-norm condition number (square `A`) and numerical rank |
| **`DIAG→` / `→DIAG`** | `GX` | `( A → [d] )` / `( [d] { r c } → A )` | Extracts main diagonal vector or constructs a diagonal matrix |
| **`ROW→` / `→ROW`** | `GX` | `( A → v_1 ... v_m m )` | Splits matrix into row vectors, or stacks `m` row vectors into a matrix |
| **`COL→` / `→COL`** | `GX` | `( A → v_1 ... v_n n )` | Splits matrix into column vectors, or combines `n` column vectors into a matrix |
| **`ROW+` / `ROW-`** | `GX` | `( A v i → A' )` / `( A i → A' v )` | Inserts row vector `v` at row `i`, or deletes and returns row `i` |
| **`COL+` / `COL-`** | `GX` | `( A v j → A' )` / `( A j → A' v )` | Inserts column vector `v` at column `j`, or deletes and returns column `j` |
| **`RSWP` / `CSWP`** | `GX` | `( A i j → A' )` | Swaps rows `i` and `j` (`RSWP`) or columns `i` and `j` (`CSWP`) |
| **`RCI` / `RCIJ`** | `GX` | `( A c i [j] → A' )` | Scales row `i` by `c` (`RCI`), or adds `c × row_i` into `row_j` (`RCIJ`) |
| **`RREF`** | `GX` | `( A → R )` | Reduced Row Echelon Form (Gauss-Jordan elimination) |
| **`LU`** | `GX` | `( A → L U P )` | Crout LU decomposition with permutation matrix (`P·A = L·U`) |
| **`QR` / `LQ`** | `GX` | `( A → Q R P )` / `( A → L Q P )` | Orthogonal-triangular factorizations (`A·P = Q·R` / `P·A = L·Q`) |
| **`SCHUR`** | `GX` | `( A → Q T )` | Schur decomposition (`A = Q·T·Qᴴ`) |
| **`EGV` / `EGVL`** | `GX` | `( A → V [λ] )` / `( A → [λ] )` | Eigenvectors and eigenvalues of square matrix `A` |
| **`SVD` / `SVL`** | `GX` | `( A → U V [σ] )` / `( A → [σ] )` | Singular Value Decomposition (`A = U·Σ·Vᴴ`) and singular values |
| **`LSQ`** | `GX` | `( B A → X )` | Minimum-norm least-squares solution to A · X ≈ B (any shape) |

---

### 31.7 Functional List Processing and Sequences (`GX`)

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`ADD`** | `GX` | `( a b → a+b )` | Element-wise addition on lists (unlike `+`, which concatenates lists!) |
| **`DOLIST`** | `GX` | `( L_1 ... L_n n prog → L' )` | Maps `prog` element-by-element across `n` lists of equal length |
| **`DOSUBS`** | `GX` | `( list n prog → L' )` | Applies `prog` across every sliding window of `n` consecutive list elements |
| **`ENDSUB`** | `GX` | `( → )` | Halts an active `DOSUBS` iteration early from inside the callback program |
| **`NSUB`** | `GX` | `( → idx )` | Returns current 1-based iteration index inside a `DOSUBS` callback |
| **`REVLIST`** | `GX` | `( { a b c } → { c b a } )` | Reverses the element order of a list |
| **`SEQ`** | `GX` | `( obj var start end step → list )` | Evaluates `obj` for `var = start..end` by `step` (`'X^2' 'X' 1 5 1 SEQ`) |
| **`SORT`** | `GX` | `( list → sorted )` | Sorts a list of reals, strings, or names in ascending order |
| **`STREAM`** | `GX` | `( list prog → res )` | Left-folds (reduces) a list with binary operator/program (`{ 2 3 4 } « * » STREAM` → `24`) |
| **`ΔLIST`** | `GX` | `( { x_1 ... x_n } → { x_2-x_1 ... } )` | First differences between consecutive elements |
| **`ΠLIST`** | `GX` | `( list → prod )` | Product of all elements in a list (`{ 2 3 5 } ΠLIST` → `30`) |
| **`ΣLIST`** | `GX` | `( list → sum )` | Sum of all elements in a list (`{ 10 20 30 } ΣLIST` → `60`) |


---

### 31.8 Binary Integers, Bases and Bitwise Operations

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`BIN` / `OCT` / `DEC` / `HEX`** | `SX+GX` | `( → )` | Selects binary, octal, decimal, or hexadecimal base for `#` integers |
| **`STWS` / `RCWS`** | `SX+GX` | `( n → )` / `( → n )` | Sets or recalls binary integer wordsize `1..64` bits (`16 STWS`) |
| **`R→B` / `B→R`** | `SX+GX` | `( x → #n )` / `( #n → x )` | Converts between real integer and unsigned binary integer |
| **`AND` / `OR` / `XOR` / `NOT`** | `SX+GX` | `( #a [#b] → #r )` | Bitwise logic on binary integers (also logical tests on reals / strings) |
| **`SL` / `SR`** | `SX+GX` | `( #a → #r )` | Logical shift left or right by 1 bit (zero-fill) |
| **`SLB` / `SRB`** | `SX+GX` | `( #a → #r )` | Logical shift left or right by 1 byte (8 bits) |
| **`ASR`** | `SX+GX` | `( #a → #r )` | Arithmetic shift right by 1 bit (preserves highest bit of current wordsize) |
| **`RL` / `RR`** | `SX+GX` | `( #a → #r )` | Circular rotate left or right by 1 bit |
| **`RLB` / `RRB`** | `SX+GX` | `( #a → #r )` | Circular rotate left or right by 1 byte (8 bits) |

---

### 31.9 Units and Dimensional Analysis

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`CONVERT`** | `SX+GX` | `( x_u1 1_u2 → y_u2 )` | Converts unit object to compatible target unit (`60_mi/h 1_m/s CONVERT`) |
| **`UBASE`** | `SX+GX` | `( x_u → y_SI )` | Reduces any unit object to fundamental SI base units (`kg`, `m`, `s`, `A`, `K`, `cd`, `mol`) |
| **`UFACT`** | `SX+GX` | `( x_u1 1_u2 → x_u2*rem )` | Factors unit `u2` out of a compound unit (`100_N*m/s 1_W UFACT` → `100_W`) |
| **`UVAL`** | `SX+GX` | `( x_u → x )` | Strips the unit, returning only the numeric magnitude |
| **`→UNIT`** | `SX+GX` | `( x y_u → x_u )` | Attaches the unit of Level 1 to the numeric scalar in Level 2 |
| **`TINC`** | `GX` | `( T_1 ΔT → T_2 )` | Adds a relative temperature increment (`20_°C 5_°C TINC` → `25_°C`) |
| **`TDELTA`** | `GX` | `( T_1 T_2 → ΔT )` | Computes temperature difference (`100_°C 20_°C TDELTA` → `80_°C`) |

---

### 31.10 Symbolic Algebra, Calculus, Polynomials and Solvers

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`ISOL`** | `SX+GX` | `( eq 'var' → 'var=...' )` | Symbolically isolates `'var'` in an equation (`'V=I*R' 'R' ISOL`) |
| **`QUAD`** | `SX+GX` | `( expr 'var' → 'var=...' )` | Solves a quadratic symbolically for `'var'` (uses `s1` unless flag `-1` set) |
| **`COLCT`** | `SX+GX` | `( alg → alg' )` | Collects like terms and combines numeric coefficients |
| **`EXPAN`** | `SX+GX` | `( alg → alg' )` | Expands products, powers, and trig/hyperbolic sums (`'(X+2)^3' EXPAN`) |
| **`SHOW`** | `SX+GX` | `( alg 'var' → alg' )` | Expands nested variable definitions referencing `'var'` inside `alg` |
| **`|`** *(Where)* | `SX+GX` | `( alg { v1 val1 ... } → res )` | Substitutes temporary values into `alg` (`'X^2+Y' { X 3 Y 1 } |` → `10`) |
| **`↓MATCH` / `↑MATCH`** | `SX+GX` | `( alg { pat repl [cond] } → alg' 1|0 )` | Pattern-matches and rewrites subexpressions top-down (`↓`) or bottom-up (`↑`) |
| **`APPLY`** | `SX+GX` | `( alg1 ... algn 'fn' → 'fn(...)' )` | Wraps `n` expressions in an unevaluated symbolic function call |
| **`LININ`** | `GX` | `( alg 'var' → 1 | 0 )` | Tests whether `alg` is linear in `'var'` |
| **`QUOTE`** | `SX+GX` | `( alg → alg )` | Prevents evaluation of an algebraic inside expressions (`'QUOTE(X)'`) |
| **`∂`** *(Differentiate)* | `SX+GX` | `( alg 'var' → d/dvar )` | Computes exact symbolic derivative (`'X^3*SIN(X)' 'X' ∂`) |
| **`∫`** *(Integrate)* | `SX+GX` | `( a b f 'var' → val/alg )` | Symbolic or adaptive Romberg numerical definite integral |
| **`Σ`** *(Summation)* | `SX+GX` | `( 'Σ(k=a,b,f)' → val )` | Evaluates finite summation from `k = a` to `b` |
| **`TAYLR`** | `SX+GX` | `( alg 'var' n → poly )` | Computes order-`n` Maclaurin/Taylor polynomial around `0` |
| **`STEQ` / `RCEQ`** | `SX+GX` | `( eq → )` / `( → eq )` | Stores Level 1 into reserved variable `EQ`, or recalls `EQ` |
| **`ROOT`** | `SX+GX` | `( eq 'var' guess → root )` | Numerically solves `eq` for `'var'` from guess or `{ g1 g2 }` bracket |
| **`SOLVR`** | `SX+GX` | `( → )` | Activates interactive HP Solve variable softkey menu for `EQ` |
| **`PROOT`** | `GX` | `( [a_n ... a_0] → [roots] )` | Finds all real and complex roots of a polynomial (`[ 1 0 1 ] PROOT`) |
| **`PCOEF`** | `GX` | `( [r_1 ... r_n] → [coeffs] )` | Expands monic polynomial coefficients from a vector of roots |
| **`PEVAL`** | `GX` | `( [coeffs] x → P(x) )` | Evaluates polynomial at real or complex `x` via Horner's method |
| **`EQNLIB` / `SOLVEQN`** | `GX` | `( → )` / `( cat eq → )` | Launches built-in Equation Library browser or solves equation `(cat, eq)` |
| **`CONLIB` / `CONST`** | `GX` | `( → )` / `( 'sym' → val )` | Opens Constants Library or recalls physical constant (`'c' CONST`) |
| **`MSOLVR` / `MINIT`** | `GX` | `( → )` | Starts Multiple-Equation Solver (`MSOLVR`) and initializes `Mpar` (`MINIT`) |
| **`MITM` / `MROOT` / `MCALC` / `MUSER`** | `GX` | `( ... )` | Sets title (`MITM`), solves target(s) (`MROOT`), marks user-entered (`MUSER`), or computes (`MCALC`) in `MSOLVR` |
| **`DARCY` / `FANNING` / `F0λ` / `SIDENS` / `WSLOG`** | `GX` | `( ... )` | Built-in engineering helper functions (pipe friction, black-body fraction, silicon density, stress) |
| **`MINEHUNT`** | `GX` | `( → )` | Launches the built-in Minehunt puzzle game |
| **`TVM` / `TVMROOT` / `TVMBEG` / `TVMEND` / `AMORT`** | `GX` | `( ... )` | Time Value of Money finance solver, begin/end payment mode, and amortization schedule |
| **`RKF` / `RKFSTEP` / `RKFERR`** | `GX` | `( ... )` | Adaptive Runge-Kutta-Fehlberg initial-value ODE solver and error estimator |
| **`RRK` / `RRKSTEP` / `RSBERR`** | `GX` | `( ... )` | Rosenbrock stiff differential equation solver and step controller |

---

### 31.11 Statistics, Regression and Probability

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`Σ+` / `Σ-`** | `SX+GX` | `( x/[row] → )` / `( → [row] )` | Appends a data point/row to `ΣDAT`, or removes and returns the last row |
| **`CLΣ`** | `SX+GX` | `( → )` | Clears statistical data matrix `ΣDAT` |
| **`RCLΣ` / `STOΣ` / `SCLΣ`** | `SX+GX` | `( → M )` / `( M → )` / `( ... )` | Recalls `ΣDAT`, stores matrix into `ΣDAT`, or autoscales plot range to `ΣDAT` |
| **`NΣ` / `COLΣ` / `XCOL` / `YCOL`** | `SX+GX` | `( → n )` / `( c1 [c2] → )` | Row count of `ΣDAT`, and column selection for `X` and `Y` |
| **`MEAN` / `TOT`** | `SX+GX` | `( → val/[vec] )` | Column arithmetic means and column totals of `ΣDAT` |
| **`SDEV` / `VAR`** | `SX+GX` | `( → val/[vec] )` | Sample standard deviation (n − 1) and sample variance |
| **`PSDEV` / `PVAR`** | `SX+GX` | `( → val/[vec] )` | Population standard deviation (n) and population variance |
| **`MINΣ` / `MAXΣ`** | `SX+GX` | `( → val/[vec] )` | Minimum and maximum values in each column of `ΣDAT` |
| **`ΣX`, `ΣY`, `ΣX2`, `ΣY2`, `ΣXY`** | `SX+GX` | `( → sum )` | Raw column sums, sums of squares, and cross-product sum |
| **`LINFIT` / `LOGFIT` / `EXPFIT` / `PWRFIT` / `BESTFIT`** | `SX+GX` | `( → )` | Selects regression model (or picks best correlation automatically) |
| **`LR` / `ΣLINE`** | `SX+GX` | `( → b m )` / `( → 'b+m*X' )` | Computes regression intercept & slope (`LR`), or builds regression equation (`ΣLINE`) |
| **`PREDV` / `PREDX` / `PREDY`** | `SX+GX` | `( x → y )` / `( y → x )` | Predicts dependent or independent variable from current regression model |
| **`CORR` / `COV` / `PCOV`** | `SX+GX` | `( → r / cov )` | Pearson correlation coefficient, sample covariance, and population covariance |
| **`BINS`** | `SX+GX` | `( min width n → [cnt] [oob] )` | Computes histogram bin frequencies and out-of-range counts |
| **`!` / `FACT`** | `SX+GX` | `( n → n! )` | Factorial (also Gamma function Γ(x + 1) for non-integers) |
| **`COMB` / `PERM`** | `SX+GX` | `( n r → k )` | Combinations C(n, r) and permutations P(n, r) |
| **`RAND` / `RDZ`** | `SX+GX` | `( → u )` / `( seed → )` | Uniform pseudo-random number in [0, 1); `0 RDZ` reseeds from RTC clock |
| **`NDIST`** | `GX` | `( μ σ² x → pdf )` | Normal probability density function value at `x` |
| **`UTPN` / `UTPT` / `UTPC` / `UTPF`** | `SX+GX` | `( params... x → P )` | Upper-tail probabilities P(X > x) for Normal, Student-t, χ², and F |
| **`RATIO` / `RECN`** | `GX` | `( ... )` | Statistical test helpers (`RECN` = reciprocal of sample size/weights) |

---

### 31.12 2D and 3D Graphics, Plotting and `GROB` Bitmaps

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`ERASE`** | `SX+GX` | `( → )` | Clears the entire `PICT` graphics canvas |
| **`DRAW` / `DRAX` / `AUTO`** | `SX+GX` | `( → )` | Plots `EQ` onto `PICT` (`DRAW`), draws axes (`DRAX`), or autoscales Y (`AUTO`) |
| **`GRAPH` / `PICTURE` / `PVIEW`** | `SX+GX` | `( → )` / `( pos → )` | Displays `PICT` full-screen interactively (`PVIEW` sets top-left pixel/coord) |
| **`TEXT`** | `SX+GX` | `( → )` | Switches display back from `PICT` graphics mode to the normal stack screen |
| **`LABEL` / `ATICK`** | `SX+GX` | `( → )` / `( step → )` | Draws numeric axis labels (`LABEL`) and sets axis tick spacing (`ATICK`) |
| **`XRNG` / `YRNG` / `PMIN` / `PMAX`** | `SX+GX` | `( min max → )` / `( (x,y) → )` | Sets horizontal/vertical display window bounds in `PPAR` |
| **`INDEP` / `DEPND` / `RES`** | `SX+GX` | `( 'v' / step → )` | Sets independent variable, dependent variable, and real or pixel (`#n`) resolution |
| **`CENTR` / `SCALE` / `ZFACTOR`** | `SX+GX` | `( (x,y) → )` / `( sx sy → )` | Re-centers plot window, scales axes, or sets default zoom factors (`ZFACTOR` GX) |
| **`PDIM`** | `SX+GX` | `( #w #h → )` | Resizes the `PICT` canvas (default `#131d #64d`, expandable for scrolling plots) |
| **`PICT`** | `SX+GX` | `( → PICT )` | Pushes the special identifier `PICT` for use with `RCL`, `STO`, `GOR`, `GXOR`, `REPL` |
| **`FUNCTION`, `CONIC`, `POLAR`, `PARAMETRIC`, `TRUTH`** | `SX+GX` | `( → )` | Selects the corresponding 2D plot engine in `PPAR` |
| **`BAR`, `HISTOGRAM`, `SCATTER`** | `SX+GX` | `( → )` | Selects statistical 2D plot types in `PPAR` |
| **`BARPLOT`, `HISTPLOT`, `SCATRPLOT`** | `SX+GX` | `( → )` | Autoscales, erases, and draws statistical bar, histogram, or scatter plots directly |
| **`DIFFEQ`** | `GX` | `( → )` | Selects 2D differential equation / phase-plane plot mode |
| **`WIREFRAME`, `YSLICE`, `PCONTOUR`, `GRIDMAP`, `PARSURFACE`, `SLOPEFIELD`** | `GX` | `( → )` | Selects the six 3D surface, conformal map, and direction-field plot modes (`VPAR`) |
| **`EYEPT`, `XVOL`, `YVOL`, `ZVOL`, `XXRNG`, `YYRNG`, `NUMX`, `NUMY`** | `GX` | `( ... )` | Sets 3D camera viewpoint, viewing box volume, input domain, and mesh grid density in `VPAR` |
| **`LINE` / `TLINE` / `BOX` / `ARC`** | `SX+GX` | `( p1 p2 ... → )` | Draws black line, XOR toggle line, rectangle, or circular arc on `PICT` |
| **`PIXON` / `PIXOFF` / `PIX?`** | `SX+GX` | `( pos → [0|1] )` | Turns pixel on, off, or tests pixel state on `PICT` (accepts `(x,y)` or `{ #x #y }`) |
| **`C→PX` / `PX→C`** | `SX+GX` | `( (x,y) ↔ { #x #y } )` | Converts between user-unit coordinates and `PICT` binary pixel coordinates |
| **`BLANK`** | `SX+GX` | `( #w #h → grob )` | Allocates a blank white `GROB` of width `#w` and height `#h` pixels |
| **`→GROB`** | `SX+GX` | `( obj font → grob )` | Renders any object into a bitmap (`font`: `0` EquationWriter, `1` mini, `2` med, `3` large) |
| **`GOR` / `GXOR`** | `SX+GX` | `( target pos src → target' )` | Composites `src` `GROB` onto `target` at `pos` via bitwise OR or XOR |
| **`LCD→` / `→LCD`** | `SX+GX` | `( → grob )` / `( grob → )` | Captures live `131 × 64` LCD into a `GROB`, or copies a `GROB` directly to the LCD |
| **`ANIMATE`** | `GX` | `( g_1 ... g_n n [opts] → )` | Loops an animation sequence of `n` `GROB` frames directly on the LCD |

---

### 31.13 Emulated Real-Time Clock, Dates and Alarms

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`DATE` / `→DATE`** | `SX+GX` | `( → d )` / `( d → )` | Reads or sets calendar date (`MM.DDYYYY` or `DD.MMYYYY` per flag `-42`) |
| **`TIME` / `→TIME`** | `SX+GX` | `( → t )` / `( t → )` | Reads or sets wall time (`HH.MMSS`) |
| **`TICKS`** | `SX+GX` | `( → #ticks )` | Returns 64-bit hardware RTC counter (`8192` ticks per second, host-synced in XWay48) |
| **`TSTR`** | `SX+GX` | `( date time → "str" )` | Formats date and time into a human-readable string (`DATE TIME TSTR`) |
| **`CLKADJ`** | `SX+GX` | `( ticks → )` | Adjusts the internal RTC clock forward or backward by `ticks` (1/8192 s) |
| **`DATE+` / `DDAYS`** | `SX+GX` | `( d n → d' )` / `( d1 d2 → n )` | Adds `n` days to a date, or counts exact days between two dates |
| **`STOALARM` / `RCLALARM`** | `SX+GX` | `( { ... } → idx )` / `( idx → { ... } )` | Schedules a new appointment/control alarm, or inspects alarm `idx` |
| **`FINDALARM` / `DELALARM`** | `SX+GX` | `( date → idx )` / `( idx → )` | Finds the first alarm at or after `date`, or deletes alarm `idx` (`0` = all) |
| **`ACK` / `ACKALL`** | `SX+GX` | `( → )` | Acknowledges the active past-due alarm or all past-due alarms |

---

### 31.14 User RPL Control Flow, Flags, Menus, UI, Debugging and Errors

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`IF` `THEN` `ELSE` `END`** | `SX+GX` | `( flag → )` | Structured conditional branching (non-zero = true, `0` = false) |
| **`CASE` `THEN` `END` `END`** | `SX+GX` | `( → )` | Multi-way conditional dispatch (first matching `THEN` branch executes) |
| **`IFT` / `IFTE`** | `SX+GX` | `( flag a [b] → ... )` | Single-line conditional execution (`IFT`) or inline ternary function (`IFTE`) |
| **`START` / `FOR` / `NEXT` / `STEP`** | `SX+GX` | `( start end → )` | Definite loops without (`START`) or with (`FOR var`) a local counter variable |
| **`DO` `UNTIL` `END`** | `SX+GX` | `( → )` | Post-test loop — runs until `UNTIL` test evaluates true (non-zero) |
| **`WHILE` `REPEAT` `END`** | `SX+GX` | `( → )` | Pre-test loop — repeats while test remains true |
| **`==`, `≠`, `<`, `≤`, `>`, `≥`** | `SX+GX` | `( a b → 1 | 0 )` | Relational comparisons (return symbolic expressions if arguments are names) |
| **`SAME`** | `SX+GX` | `( a b → 1 | 0 )` | Exact type-and-value identity check (always returns `1` or `0`, never symbolic) |
| **`SF` / `CF`** | `SX+GX` | `( n → )` | Sets (`1`) or clears (`0`) system flag `-64..-1` or user flag `1..64` |
| **`FS?` / `FC?` / `FS?C` / `FC?C`** | `SX+GX` | `( n → 1 | 0 )` | Tests whether flag `n` is set or clear (`C` variants also clear the flag) |
| **`RCLF` / `STOF`** | `SX+GX` | `( → { #s #u } )` / `( { #s #u } → )` | Saves or atomically restores all 64 system flags and 64 user flags |
| **`MENU` / `TMENU` / `RCLMENU`** | `SX+GX` | `( n/list → )` / `( → n )` | Switches active softkey menu by ID, shows a temporary custom menu, or reads ID |
| **`ASN` / `DELKEYS` / `RCLKEYS` / `STOKEYS`** | `SX+GX` | `( ... )` | Assigns, deletes, backs up, or restores `USR` mode custom keyboard bindings |
| **`PROMPT` / `INPUT`** | `SX+GX` | `( "msg" ... → ... )` | Halts for user stack input (`PROMPT`) or captures an edited command-line string (`INPUT`) |
| **`DISP` / `CLLCD` / `FREEZE`** | `SX+GX` | `( obj row → )` / `( n → )` | Writes text to display row `1..7`, clears LCD, or freezes display area until keypress |
| **`BEEP`** | `SX+GX` | `( freq dur → )` | Emits piezo tone via XWay48 HAL audio (`440 .2 BEEP`) |
| **`WAIT` / `KEY`** | `SX+GX` | `( s → [rc.p] )` / `( → rc.p 1 | 0 )` | Pauses `s` seconds (`0 WAIT` waits for key and returns code); `KEY` polls non-blocking |
| **`OFF`** | `SX+GX` | `( → )` | Powers off the emulated calculator (`SHUTDN` idle; resumes on `ON`) |
| **`CHOOSE`** | `GX` | `( "t" { items } idx → item 1 | 0 )` | Displays a native scrollable selection dialog |
| **`INFORM`** | `GX` | `( "t" { flds } fmt { rst } { init } → { vals } 1 | 0 )` | Displays a native multi-field interactive Input Form |
| **`MSGBOX`** | `GX` | `( "msg" → )` | Displays a framed popup message box with an `OK` button |
| **`HALT` / `CONT` / `KILL`** | `SX+GX` | `( → )` | Pauses program for inspection (`HALT`), resumes (`CONT`), or aborts all halted code (`KILL`) |
| **`DBUG` / `SST` / `SST↓` / `NEXT`** | `SX+GX` | `( 'prog' → )` / `( → )` | Launches single-step debugger, steps over/into subroutines, or previews next step |
| **`IFERR` `THEN` `[ELSE]` `END`** | `SX+GX` | `( → )` | Structured exception trap catching any ROM or user error cleanly |
| **`ERRN` / `ERRM` / `ERR0` / `DOERR`** | `SX+GX` | `( → #code / "msg" )` / `( err → )` | Reads last error code/text, clears error state, or raises a custom error |
| **`VERSION`** | `SX+GX` | `( → "ver" "copy" )` | Pushes the exact ROM revision string (e.g., `"Version HP48-J"` or `"Version HP48-R"`) |

---

### 31.15 Virtual Printing and Serial / Kermit / XMODEM I/O

| Command | ROM | Stack `( Before → After )` | Description and Example |
| :--- | :---: | :--- | :--- |
| **`PR1` / `PRST` / `PRSTC`** | `SX+GX` | `( → )` | Emits Level 1, full stack, or compact stack to virtual IR/Serial stream |
| **`PRVAR` / `PRLCD` / `CR`** | `SX+GX` | `( 'var' → )` / `( → )` | Emits variable contents, raw LCD graphics bitmap, or a newline |
| **`DELAY` / `OLDPRT`** | `SX+GX` | `( sec → )` / `( → )` | Sets inter-line printer delay (`PRTPAR`), or toggles legacy 82240A charset mode |
| **`SEND` / `RECV` / `KGET`** | `SX+GX` | `( 'name' / { names } → )` | Transfers variable(s) via Kermit over XWay48's virtual PTY (`--terminal`) |
| **`SERVER` / `FINISH` / `PKT`** | `SX+GX` | `( → )` / `( "cmd" "arg" → )` | Enters Kermit server mode, closes remote server, or sends a server command packet |
| **`KERRM`** | `SX+GX` | `( → "msg" )` | Returns the most recent Kermit transfer error message |
| **`BAUD` / `PARITY` / `CKSM` / `TRANSIO`** | `SX+GX` | `( n → )` | Sets baud rate (`9600`), parity (`0..4`), checksum (`1..3`), and ASCII translation (`0..3`) in `IOPAR` |
| **`OPENIO` / `CLOSEIO`** | `SX+GX` | `( → )` | Opens or closes the virtual serial UART port explicitly |
| **`XMIT` / `SRECV` / `BUFLEN`** | `SX+GX` | `( "s" → [rem] 1|0 )` / `( n → "s" 1|0 )` | Raw serial transmit, receive `n` bytes, and query unread receive buffer length |
| **`STIME` / `SBRK`** | `SX+GX` | `( sec → )` / `( → )` | Sets serial receive timeout in seconds, or transmits a serial break signal |
| **`XSEND` / `XRECV`** | `GX` | `( 'name' → )` | High-speed 128-byte block **XMODEM** binary send and receive over XWay48's virtual PTY |
