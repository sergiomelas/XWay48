# 🪟 XWAY48 WINDOWS ZERO-DLL BACKEND & CROSS-BUILD SPECIFICATION (`HAL_WINDOWS_BACKEND`)

> **Canonical Specification for Zone 3D Native Windows Drivers (`hal/Windows/`), Linux MinGW-w64 Static Cross-Compilation & Zero-DLL PE32+ Verification (`Win 7 ⟷ 11+`)**  
> **Mandate:** Compiled 100% on Linux — Zero Compilers or Runtimes Required on Windows  
> **Target Assets:** Standalone Zero-DLL `build/windows/xway48.exe` & 64-bit NSIS Installer (`zlib`) `build/windows/XWay48-<ver>-Setup.exe`  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-WIN-007` • **Revision `2.2`** (`2026-11-29` • `v0.1.0` Public Beta 1 & `MOC-0.0.4-TIME-001` — Persistent Pure-Mono WinMM `waveOut` SPSC Audio, QPC-Interpolated Wall Clock, `CreateMutexW`, `PathCreateFromUrlW`+`ShellExecuteW`, In-Process `WinHTTP`+`zlib` & AV Hygiene)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md)

---

## 📌 Table of Contents

1. [Linux-Hosted Cross-Compilation Pipeline (`builders/windows/BuildWin.sh`)](#1-linux-hosted-cross-compilation-pipeline-builderswindowsbuildwinsh)
2. [Zero-DLL PE32+ Monolith Binary Architecture (`xway48.exe`)](#2-zero-dll-pe32-monolith-binary-architecture-xway48exe)
3. [Zone 3D Module-by-Module Technical Specification (`hal/Windows/`)](#3-zone-3d-module-by-module-technical-specification-halwindows)
4. [Zero-DLL Evergreen OS Allowlist Gate (`objdump -p`) & NSIS Packaging](#4-zero-dll-evergreen-os-allowlist-gate-objdump--p--nsis-packaging)

---

## 1. Linux-Hosted Cross-Compilation Pipeline (`builders/windows/BuildWin.sh`)

```mermaid
flowchart TD
    subgraph HOST ["🐧 Linux Host Build Environment (Debian / Ubuntu)"]
        direction TB
        Z1["Zone 1 Saturn Core (src/core/ + src/*.c) — 0 #ifdef _WIN32"] --> CROSS["x86_64-w64-mingw32-gcc (GNU11 -O2)"]
        Z2["Zone 2 Frozen Contracts (hal/Interfaces/)"] --> CROSS
        Z3A["Zone 3A Shared GTK3/Cairo/Pango UI (src/frontend/gtk3/)"] --> CROSS
        Z3D["Zone 3D Windows Drivers (hal/Windows/{audio,serial,runtime}_win32.c)"] --> CROSS

        SYSROOT["4-Tier Static MinGW-w64 Sysroot (libgtk-3.a • libcairo.a • libpangocairo-1.0.a • libglib-2.0.a)"] --> LINK["Static Group Linker (-mwindows -static -static-libgcc)"]
        CROSS --> LINK

        LINK --> GATE["Zero-DLL Gate (x86_64-w64-mingw32-objdump -p: Evergreen OS DLLs Only)"]
        GATE --> EXE["build/windows/xway48.exe (Portable Zero-DLL PE32+)"]
        EXE --> NSIS["makensis (BuildNsis.sh) -> build/windows/XWay48-{ver}-Setup.exe"]
    end

    subgraph TARGET ["🪟 Clean Windows 7 ⟷ 11+ Host (Zero Dev Tools / Zero External DLLs)"]
        EXE ==>|"Double-Click Portable"| RUN["XWay48 Native Win32 Window"]
        NSIS ==>|"64-bit Installer"| RUN
    end
```

---

## 2. Zero-DLL PE32+ Monolith Binary Architecture (`xway48.exe`)

```mermaid
flowchart TD
    subgraph PE ["XWAY48 MONOLITHIC STANDALONE EXECUTABLE (build/windows/xway48.exe)"]
        direction TB
        APP["Zone 1 Saturn Core + Zone 2 Translators + Zone 3A GTK3 UI + Zone 3D hal/Windows/"]
        STATIC["Statically Linked Userland (.a): libgtk-3.a (Win32 Backend) • libcairo.a • libpango-1.0.a • libharfbuzz.a • libglib-2.0.a • libpixman-1.a • libpng • zlib"]
        APP --> STATIC
    end

    subgraph OS_DLLS ["Stock Windows 7 ⟷ 11+ Evergreen OS DLLs (System32 Only)"]
        direction LR
        D1["KERNEL32.DLL • ADVAPI32.DLL • USER32.DLL • IMM32.DLL"]
        D2["GDI32.DLL • MSIMG32.DLL • DWMAPI.DLL • UXTHEME.DLL"]
        D3["SHELL32.DLL • SHLWAPI.DLL • COMDLG32.DLL • COMCTL32.DLL"]
        D4["OLE32.DLL • OLEAUT32.DLL • UUID • WINMM.DLL • USP10.DLL • WS2_32.DLL"]
    end

    PE ==>|"Dynamic Link to Stock Windows OS Only"| OS_DLLS
```

---

## 3. Zone 3D Module-by-Module Technical Specification (`hal/Windows/`)

| File | Zone 2 Contract Implemented | Stock Win32 APIs Used |
| :--- | :--- | :--- |
| **`hal/Windows/audio_win32.c`** | `x48_audio_hal.h` | `CreateThread`, persistent WinMM `waveOutOpen` / `waveOutWrite` (`44.1 kHz` 1-ch mono S16LE double-buffered lock-free SPSC ring locked to `saturn_ns` + `end_note`) |
| **`hal/Windows/serial_win32.c`** | `x48_serial_hal.h` | Clean non-blocking stub (future Named Pipe `\\.\pipe\xway48-wire` / COM port) |
| **`hal/Windows/runtime_win32.c`** | `x48_runtime_hal.h` | `QueryPerformanceCounter`, `timeBeginPeriod(1)` + `Sleep`, QPC-interpolated `GetSystemTimeAsFileTime` (~1 µs wall clock, Win7–11 evergreen), `_mkdir`, `signal(SIGINT/SIGTERM)`, in-process **`WinHTTP`** (`WINHTTP.DLL`) + **`zlib`** ZIP extraction (zero child processes), `CreateMutexW` single-instance lock, `PathCreateFromUrlW` + **`ShellExecuteW`** native URI/folder opener (zero `gspawn-win64-helper.exe`), `g_libintl_*` static bridge |
| **`hal/Windows/xway48.rc` & `xway48.manifest`** | PE32+ Resources | Per-Monitor V2 HiDPI + UTF-8 + Win 7–11 manifest (`1 24`), 7-resolution `xway48.ico` (`101 ICON`), `VS_VERSION_INFO` compiled via `x86_64-w64-mingw32-windres` |

---

## 4. Zero-DLL Evergreen OS Allowlist Gate (`objdump -p`) & NSIS Packaging

- **Forbidden DLLs:** Zero `libgtk-3*.dll`, `libcairo*.dll`, `libglib*.dll`, `libgcc_s*.dll`, `libwinpthread*.dll`, `cygwin1.dll`, or `msys-2.0.dll` may appear in `x86_64-w64-mingw32-objdump -p build/windows/xway48.exe`.
- **Sysroot Discovery:** `BuildWin.sh` probes `$XWAY48_WIN32_SYSROOT` or `./deps/win32/sysroot` (with optional external 4-Tier static MinGW-w64 GTK3 sysroot reuse so libraries need not be duplicated on disk).
- **64-bit NSIS Installer (`builders/windows/BuildNsis.sh`):** Packages `xway48.exe`, `xway48.ico`, `VERSION`, `COPYING`, and `USER_GUIDE.md` into `build/windows/XWay48-<ver>-Setup.exe` with `SetCompressor zlib` (low-entropy AV hygiene, zero `taskkill /F`), `MUI_ICON`, `DisplayIcon`, `App Paths\xway48.exe`, Start Menu shortcuts, and `SHChangeNotify`.
