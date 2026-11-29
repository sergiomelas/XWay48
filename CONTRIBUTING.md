# 🤝 Contributing to XWay48

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026

Thank you for considering contributing to **XWay48**! 🎉

XWay48 is a native **Wayland** and **Multi-OS** HP 48SX / HP 48GX Saturn calculator emulator engineered with a strict **Deep 3-Zone / 4-Contract ISO C11 Hardware Abstraction Layer (`MOC-0.0.1-HAL-001`)**, running natively across **Linux Wayland**, **FreeBSD Wayland**, and **Windows (`7 ⟷ 11+` Zero-DLL)**.

Whether you are reporting a bug, reviewing or contributing translations, testing on another Wayland compositor, packaging for a distribution, or submitting code, this guide explains our engineering standards and qualification workflow.

---

## 📌 Table of Contents

1. [Current Project Status & Roadmap](#-current-project-status--roadmap)
2. [How to Contribute](#-how-to-contribute)
   - [Track 1: Localization & Translations (i18n)](#track-1-localization--translations-i18n)
   - [Track 2: Reporting Bugs & Feature Requests](#track-2-reporting-bugs--feature-requests)
   - [Track 3: Testing on Additional Compositors & Systems](#track-3-testing-on-additional-compositors--systems)
   - [Track 4: Distribution Packaging](#track-4-distribution-packaging)
3. [Development & Coding Standards](#-development--coding-standards)
   - [The 3-Zone HAL Purity Rule & 6-Gate Firewall](#the-3-zone-hal-purity-rule--6-gate-firewall)
   - [Core Handshake Mandate (Zero Host Timers)](#core-handshake-mandate-zero-host-timers)
   - [Building Locally](#building-locally)
   - [ISA-88 Factory Acceptance Testing (FAT)](#isa-88-factory-acceptance-testing-fat)
4. [Submitting Pull Requests (PRs)](#-submitting-pull-requests-prs)

---

## 🗺️ Current Project Status & Roadmap

* **Current Public Beta Release:** `v0.1.0` (**Public Beta 1** — Promoted from `100.0%` 7-platform ISA-88 qualified Alpha `v0.0.4` [`175/175`: `83 [ok]` + `85 [ko->ok]` across `14` unique FAT test IDs + `7 [ko->imp]`, `0 [ko]` • `40` lifetime unique bugs squashed] in [`FAT/2026-11-29 FAT 0.0.4.txt`](FAT/2026-11-29%20FAT%200.0.4.txt)).
* **Active Beta 1 FAT:** [`FAT/2026-11-29 FAT 0.1.0.txt`](FAT/2026-11-29%20FAT%200.1.0.txt) (`168 [ok]` consolidated per Phase B.1 + `7 [ko->test]` Phase B.3 carry-over on `4.1` `V004-EE-001` deferred to Beta 2, `0 [ko]`).
* **Public Roadmap (`v0.1.0` ➔ `v1.0.0`):**
  - **Public Beta 1 (`v0.1.0` — Nov–Dec 2026):** Open for community field testing, bug reports, and native-speaker translation review.
  - **Public Beta 2 (`v0.2.0` — Jan–Mar 2027):** Community bug fixes, polish (including `V004-EE-001`), and feature freeze in March 2027.
  - **Stable Release (`v1.0.0` — 2027):** Production-stable release across all 7 Tier 1 platforms + SignPath.io open-source Windows code signing.
* **7 Qualified Tier 1 Platforms:**
  - **Linux Wayland (`hal/Linux/`):** **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **`Labwc` (`wlroots`)** — zero `libX11`/`libXext` direct linkage.
  - **FreeBSD 14.x / 15.x & GhostBSD Wayland (`hal/BSD/`):** **KDE Plasma 6 (`KWin`)**, **GNOME Shell (`Mutter`)**, and **`Labwc` (`wlroots`)** — native OSS `/dev/dsp`, POSIX `posix_openpt`, zero `/proc` and zero `/sys`.
  - **Windows (`Win32 / DWM`, `7 ⟷ 11+`, `hal/Windows/`):** Zero-DLL PE32+ monolith (`build/windows/xway48.exe`) + 64-bit NSIS installer (`build/windows/XWay48-0.1.0-Setup.exe`), cross-compiled on Linux.

---

## 🚀 How to Contribute

### Track 1: Localization & Translations (i18n)

XWay48 embeds **9 languages directly in RAM via GLib `GResource`** (`en`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru`, `zh_CN` — `102/102` strings, `100%` coverage, zero external `/usr/share/locale/` files). See [`po/README.md`](po/README.md) for the monolithic architecture.

- **Community Localization Contributors:** **[@sfs-pra](https://github.com/sfs-pra) (sfs)** — Russian (**Русский**, `ru`, `102/102`).

#### How to Refine an Existing Language or Add a New Language
1. Open [`po/generate_translations.py`](po/generate_translations.py) (**sole source of truth** — never edit `.po` or `.pot` files manually).
2. Refine translations or add a new locale code (e.g. `pl`, `pt_BR`, `nl`, `ja`) to the structured Python dictionary and `languages` list.
3. Preserve GTK mnemonics (`_File`, `_Edit`, `_Help`) and format specifiers (`%s`, `%d`) faithfully; escape ampersands as `&amp;` wherever Pango XML markup is used.
4. Regenerate and validate all `.po` catalogs:
   ```bash
   python3 po/generate_translations.py
   ```
5. Verify zero errors with `msgfmt`:
   ```bash
   msgfmt -c -v po/<lang>.po -o /dev/null
   ```
6. Test live using [`FAT/Test Files/Freedesktop/Localization/switch_lang.sh`](FAT/Test%20Files/Freedesktop/Localization/switch_lang.sh) (Linux/FreeBSD) or [`FAT/Test Files/Windows/Localization/switch_lang.ps1`](FAT/Test%20Files/Windows/Localization/switch_lang.ps1) (Windows).

---

### Track 2: Reporting Bugs & Feature Requests

When opening an issue on [GitHub Issues](https://github.com/sergiomelas/xway48/issues), please include:
1. **Operating System & Version:** (e.g. Ubuntu 26.04, Fedora 42, FreeBSD 15.0, Windows 11 24H2).
2. **Desktop Environment & Compositor:** (e.g. KDE Plasma 6 / KWin, GNOME 47 / Mutter, Labwc, Win32 DWM).
3. **XWay48 Version:** run `xway48 --version`.
4. **HP 48 ROM Variant:** `HP 48GX` (e.g. Rev R) or `HP 48SX` (e.g. Rev J).
5. **Steps to Reproduce & Expected vs. Actual Behavior.**

---

### Track 3: Testing on Additional Compositors & Systems

Community testing is warmly welcome on additional Wayland compositors and architectures:
* **Sway**, **Hyprland**, **Wayfire** (`wlroots`)
* **COSMIC Desktop** (`cosmic-comp`)
* **ARM64 / aarch64** Linux & FreeBSD hosts

---

### Track 4: Distribution Packaging

Official build and packaging scripts live in [`builders/`](builders/README.md) outputting to [`build/`](build/README.md):
* **Debian / Ubuntu** (`.deb`): `XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh` ➔ `build/linux/`
* **Fedora / openSUSE / RHEL** (`.rpm`): `XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh` ➔ `build/linux/`
* **FreeBSD / GhostBSD** (`.pkg`, native on FreeBSD): `./builders/bsd/BuildPkg.sh` ➔ `build/bsd/`
* **Windows (`7 ⟷ 11+`, Linux cross-build)** (Zero-DLL `.exe` + NSIS): `./builders/windows/BuildNsis.sh` ➔ `build/windows/`

Community packages for **Arch AUR (`PKGBUILD`)**, **Nix / NixOS**, **Gentoo**, **Alpine APK**, and **Flatpak** are warmly welcome.

---

## 💻 Development & Coding Standards

### The 3-Zone HAL Purity Rule & 6-Gate Firewall

> [!IMPORTANT]
> **Prime Architectural Directive:**  
> `HAL = Strictly the driver, bridge, protocol, surface-negotiation, and OS kernel/hardware/IPC interface layer.`

All architecture contracts are governed by [`Documentation/Architecture/README.md`](Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001`) and its 6 domain specifications, and enforced automatically by the **6-Gate HAL Purity Firewall** in every builder:
- **Zone 1 (`src/core/`, `src/*.c` → `libx48core.a`):** Pure ISO C11 Saturn Core. Zero X11, GTK, Cairo, Pango, Wayland, PulseAudio, OSS, WinMM, or OS-driver headers.
- **Zone 2 (`hal/Interfaces/`):** 4 frozen pure ISO C11 boundary translator headers (`x48_{display,audio,serial,runtime}_hal.h` + `x48_frontend.h`).
- **Zone 3A (`src/frontend/gtk3/`):** Shared modular Vala + GTK3 + Cairo + PangoCairo UI compiled identically across all 7 platforms. Zero `#ifdef _WIN32` / `#ifdef __FreeBSD__` or direct OS driver includes.
- **Zone 3B/3C/3D (`hal/{Linux,BSD,Windows}/`):** Mutually exclusive link-time OS drivers (`hal/README.md`). Zero cross-talk.
- **Zero-Hack Mandate:** Always use official, documented APIs and typed contracts (e.g. `gdk_wayland_window_announce_csd/ssd()`, `x48_hal_open_uri()`, in-process `WinHTTP` + `zlib`, `"rb"`/`"wb"` binary I/O). Never use XWayland fallbacks, `SIGALRM`/`pause()`, `Process.spawn_sync` on Windows, or `GDK_HINT_MAX_SIZE`.

### Core Handshake Mandate (Zero Host Timers)

- **All interaction with the Saturn emulator MUST be based on deterministic hardware handshakes with the core** (e.g. `x48_core_is_kbd_ready()`, `x48_core_get_kbd_tail()`, `x48_core_get_period_seq()`, `x48_core_is_pll_locked()`).
- Never use wall-clock delay timers (`GLib.Timeout.add`), host sleeps, or millisecond polling thresholds for key injection, synchronization, clipboard paste, or demos.

### Building Locally

Always run OS builders **sequentially** (never concurrently on shared `build/` / `builddir/`):

```bash
# Clone the repository
git clone https://github.com/sergiomelas/xway48.git
cd xway48

# Linux: Build standalone executable + 6-Gate Firewall (or BuildDeb.sh / BuildRpm.sh)
XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh

# Run locally
./build/linux/xway48 --version
./build/linux/xway48
```

### ISA-88 Factory Acceptance Testing (FAT)

XWay48 adheres to the formal **ISA-88 Qualification Standard** documented in [`FAT/XWAY48_LIFETIME_BUG_REGISTER.md`](FAT/XWAY48_LIFETIME_BUG_REGISTER.md) covering **175** validation points across all **7 Tier 1 platforms** (`FAT/Template/FAT Template.txt`):
* 🛑 **MANDATORY PR & FORK QUALIFICATION POLICY:**
  - **No code pull request from forks will be accepted or merged without an accompanying executed FAT document.**
  - Generate your test report directly from [`FAT/Template/FAT Template.txt`](FAT/Template/FAT%20Template.txt), strictly named:
    ```text
    FAT/<YYYY-MM-DD> FAT from <Contributor Name> <version>.txt
    ```
    *(e.g., `FAT/2026-12-05 FAT from JaneDoe v0.1.0.txt`, keeping all lines `<= 88` columns)*.
  - The project maintainer will **NOT** test unverified third-party code PRs across all 7 platforms on your behalf. Submissions without an executed FAT document will be closed without review.

---

## 📬 Submitting Pull Requests (PRs)

1. **Fork the repo** and create your branch from `master`:
   ```bash
   git checkout -b fix/my-focused-fix
   ```
2. **Keep PRs focused:** One bugfix, translation, or feature per PR.
3. **Pass all 6 Firewall Gates with 0 warnings:** Run `./builders/linux/BuildDeb.sh` (and/or `./builders/bsd/BuildPkg.sh` / `./builders/windows/BuildNsis.sh`).
4. **Attach your executed FAT report** (required for all code/UI/HAL PRs; for translation-only PRs attach `msgfmt -c -v` output and live verification notes).
5. **Respect copyright governance:** Preserve upstream `x48` GPL lines on inherited files; never copy legacy upstream copyrights onto newly created files.
6. **Open your Pull Request** referencing any relevant GitHub Issue.

Thank you for helping preserve the HP 48SX & HP 48GX on modern Wayland, FreeBSD, and Windows desktops! 🧮🚀
