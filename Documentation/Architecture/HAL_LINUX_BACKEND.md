# 🐧 XWAY48 LINUX BACKEND, BUILD & PACKAGING SPECIFICATION (`HAL_LINUX_BACKEND`)

> **Canonical Specification for Zone 3 Linux Build Pipeline, Dual-Zone HAL Purity Firewall & `.deb`/`.rpm` Packaging**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-LIN-005` • **Revision `1.0`** (`2026-11-28` • `MOC-0.1.0-ARCH-001` Design-Before-Build)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md) • [HAL_WINDOWS_BACKEND.md](HAL_WINDOWS_BACKEND.md)

---

## 1. Build System (`Meson + Ninja`)

XWay48 retires legacy GNU Autotools (`configure.ac`, `Makefile.am`) in favor of **Meson + Ninja**:
- **Compiler Standard:** C11 (`c_std=gnu11`), `-Wall -Wextra`, GCC 16+ / Clang compatible.
- **Target Isolation:**
  - `libx48core.a`: Static library compiled strictly from `src/core/` with **zero** GUI/X11/Wayland dependencies.
  - `xway48`: Monolithic executable linking `libx48core.a` + `src/frontend/gtk3/` + `hal/Linux/` against `gtk+-3.0`, `cairo`, and optional `libpulse-simple` / `readline`.
  - CLI utilities: `dump2rom`, `mkcard`, `checkrom` compiled cleanly from `src/core/` without GUI dependencies.

---

## 2. Non-Interactive Builder Scripts (`builders/linux/`)

Following WayPlank's proven `builders/{linux,bsd,windows}/` $\rightarrow$ `build/{linux,bsd,windows}/` layout (introduced in `v0.5.0` / M4):

| Script | Responsibility | Deliverable |
| :--- | :--- | :--- |
| `builders/linux/BuildBin.sh` | Runs the automated **Dual-Zone HAL Purity Firewall**, invokes `meson setup` / `ninja`, verifies `0` warnings and `0` `libX11` linkage via `ldd`. | `build/linux/xway48` (+ CLI tools) |
| `builders/linux/BuildDeb.sh` | Calls `BuildBin.sh`, stages `/usr/bin/xway48`, `.desktop`, icon, manpage, and builds a clean Debian package (`WAYPLANK_NO_PROMPT=1` / `XWAY48_NO_PROMPT=1` non-interactive). | `build/linux/xway48_<ver>_amd64.deb` |
| `builders/linux/BuildRpm.sh` | Calls `BuildBin.sh` and builds a clean RPM package for Fedora/openSUSE/RHEL. | `build/linux/xway48-<ver>-1.x86_64.rpm` |

---

## 3. Linux Runtime Dependencies

- **Runtime (Minimal):** `libgtk-3-0`, `libcairo2`, `libpulse0` (optional for beeper), `libreadline8` (optional for CLI debugger).
- **Build-Time:** `meson`, `ninja-build`, `gcc`, `pkg-config`, `libgtk-3-dev`, `libcairo2-dev`, `libpulse-dev` (optional), `libreadline-dev` (optional).
- **Zero X11 Dev Dependencies:** `libx11-dev`, `libxext-dev`, and `libxt-dev` are **NOT** required to build or run XWay48.
