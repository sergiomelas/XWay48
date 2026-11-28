# XWay48 Multi-OS Build & Packaging System (`builders/`)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Architecture Reference:** [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) • [`HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) • [`HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) • [`HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md)  
> **Precompiled Outputs:** [`build/README.md`](../build/README.md)

---

## 1. 1:1 Symmetry with the 3-Zone Dichotomic HAL

```text
hal/Linux/   ↔  builders/linux/   ➔  build/linux/
hal/BSD/     ↔  builders/bsd/     ➔  build/bsd/
hal/Windows/ ↔  builders/windows/ ➔  build/windows/
```

All intermediate object files live strictly inside `builddir/` (gitignored), keeping `build/{linux,bsd,windows}/` clean and deliverable-only.

---

## 2. Builder Script Matrix (Run Sequentially from Repository Root)

| Directory | Script | Build Host | Output Deliverables |
| :--- | :--- | :--- | :--- |
| **`builders/linux/`** | [`BuildBin.sh`](linux/BuildBin.sh) | Linux (Native) | `build/linux/{xway48,dump2rom,mkcard,checkrom}` |
| **`builders/linux/`** | [`BuildDeb.sh`](linux/BuildDeb.sh) | Linux (Native) | `build/linux/xway48_<ver>_amd64.deb` |
| **`builders/linux/`** | [`BuildRpm.sh`](linux/BuildRpm.sh) | Linux (Native) | `build/linux/xway48-<ver>-1.x86_64.rpm` |
| **`builders/bsd/`** | [`BuildBsd.sh`](bsd/BuildBsd.sh) | FreeBSD (Native) | `build/bsd/{xway48,dump2rom,mkcard,checkrom}` |
| **`builders/bsd/`** | [`BuildPkg.sh`](bsd/BuildPkg.sh) | FreeBSD (Native) | `build/bsd/xway48-<ver>.pkg` |
| **`builders/windows/`** | [`BuildWin.sh`](windows/BuildWin.sh) | Linux (Cross) | `build/windows/xway48.exe` (Zero-DLL PE32+) |
| **`builders/windows/`** | [`BuildNsis.sh`](windows/BuildNsis.sh) | Linux (Cross) | `build/windows/XWay48-<ver>-Setup.exe` |

### Quick Commands
```bash
# Linux — Debian/Ubuntu (.deb), then Fedora/openSUSE (.rpm) sequentially
XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh
XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh

# FreeBSD — Run natively on FreeBSD 14.x / 15.x / GhostBSD
./builders/bsd/BuildPkg.sh

# Windows — Cross-compile Zero-DLL monolith + 64-bit NSIS installer on Linux
XWAY48_NO_PROMPT=1 ./builders/windows/BuildNsis.sh
```
