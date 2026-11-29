# 🪟 XWay48 Windows FAT Cheatsheet (`Windows 7 ⟷ 11+`)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026

## 1. Install & Zero-DLL Verification
1. Run `build\windows\XWay48-0.0.3-Setup.exe` (or run standalone `build\windows\xway48.exe`).
2. Verify Start Menu icon, Taskbar icon, `Add/Remove Programs` icon, and zero missing DLL dialogs.

## 2. Windows-Specific Functional Checks
1. **In-Process WinHTTP + zlib ROM Wizard:** Click **Download from hpcalc.org…** → verify `gxrom-r.zip` and `sxrom-j.zip` download and extract in-process with zero console flash and clean AV status.
2. **Maximize / Restore & Per-Monitor V2 HiDPI:** Click the native Maximize button → verify full workarea height (no collapse to `240×483`); click Restore → returns to previous size/position.
3. **Real-Time Clock (`-40 SF`) & WinMM Audio:** Verify `0.0 s` clock drift over 60s and clean `waveOut` beeper audio.
4. **9-Language Embedded Localization (PowerShell):**
   ```powershell
   .\FAT\Test Files\Windows\Localization\switch_lang.ps1 it
   .\FAT\Test Files\Windows\Localization\switch_lang.ps1 fr
   .\FAT\Test Files\Windows\Localization\switch_lang.ps1 zh_CN
   .\FAT\Test Files\Windows\Localization\switch_lang.ps1 en
   ```
5. **Embedded User Guide (`Help → User Guide…`):** Verify default Windows browser opens `%LOCALAPPDATA%\xway48\xway48_user_guide.html` with dark/light theme and online auto-translator.
6. **Corrupted `settings.ini` Resilience:**
   ```powershell
   .\FAT\Test Files\Windows\Environment\Test-Environments.ps1 Corrupted
   # Launch xway48.exe -> verify clean RAM defaults and faulty file untouched on disk
   .\FAT\Test Files\Windows\Environment\Test-Environments.ps1 restore
   ```
