# 🪟 XWAY48 WINDOWS BACKEND BLUEPRINT (`HAL_WINDOWS_BACKEND`)

> **Future Design-Before-Build Specification for Zone 3 Zero-DLL Windows Plug-In (`v0.6.0+`)**  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **ISA-88 Document Control & MOC:** `DOC-ARCH-WIN-007` • **Revision `1.0`** (`2026-11-28` • Future Blueprint — Symmetry with WayPlank `v0.7.3`)  
> **Companion Specifications:** [Master Architecture (`README.md`)](README.md) • [HAL_LINUX_BACKEND.md](HAL_LINUX_BACKEND.md) • [HAL_BSD_BACKEND.md](HAL_BSD_BACKEND.md)

---

## 1. Plug-In Scope (Zero Zone 1 / Zone 2 Edits)

Following WayPlank's proven `v0.7.3` Zero-DLL static MinGW cross-build architecture (`gtk+-3.0` `-Dwin32_backend=true` + static `cairo`), XWay48 will compile the exact same **Zone 1 Saturn Core (`libx48core.a`)** and **GTK3/Cairo UI (`src/frontend/gtk3/`)** into a single standalone PE32+ executable (`build/windows/xway48.exe`):

| Subsystem | Linux (`hal/Linux/`) | Windows (`hal/Windows/`) |
| :--- | :--- | :--- |
| **Windowing / UI** | `src/frontend/gtk3/` (Wayland GDK) | `src/frontend/gtk3/` (Win32 GDK — Shared 100%) |
| **Beeper Audio** | `libpulse-simple` | WinMM `waveOut*` or WASAPI PCM stream |
| **Serial Wire/IR** | Unix98 PTY (`/dev/pts/N`) | Win32 Named Pipes (`\\.\pipe\xway48-*`) / COM port |
| **Storage Paths** | `~/.config/xway48`, `~/.local/share/xway48` | `%APPDATA%\xway48` / `%LOCALAPPDATA%\xway48` |
| **Build & Packaging** | `builders/linux/BuildDeb.sh` | `builders/windows/{BuildWin,BuildNsis}.sh` $\rightarrow$ `build/windows/xway48.exe` |
