# 🐧 XWay48 Linux Compositors FAT Cheatsheet (KWin • Mutter • Labwc)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026

## 1. Install & Verify Zero-X11 Purity
```bash
sudo apt install ./build/linux/xway48_0.0.3_amd64.deb
readelf -d /usr/bin/xway48 | grep -E 'libX11|libXext' && echo "FAIL" || echo "PASS: 0 X11"
```

## 2. Core Functional Checks (All 3 Compositors)
1. **First-Run ROM Wizard:** Launch `xway48` with empty `~/.local/share/xway48/roms/` → verify **Download from hpcalc.org…** (`gxrom-r.zip`, `sxrom-j.zip`) and **Import Local File…**.
2. **Real-Time Clock Lock (`-40 SF`):** Type `40 +/-` `ENTER` `SF` (or press `LEFT-SHIFT` `TIME`) → compare LCD clock against wall clock for 60s (`0.0 s` drift).
3. **Hardware Self-Test:** Hold `ON` (`Esc`) + `E` (`F5`) → verify HP 48 self-test passes and audio beeper clicks cleanly via PipeWire/PulseAudio.
4. **Frameless Mode & Bezel Drag:** Right-click LCD (or `View → Frameless Mode`) → verify native Wayland CSD/SSD toggle, drag by bezel, resize smoothly (`1:2` aspect), Maximize/Restore cleanly.
5. **Embedded User Guide & 9 Languages:**
   - Open `Help → User Guide…` → verify dark/light Markdown page opens in browser and online language switcher translates prose while preserving `<code>` blocks.
   - Test embedded UI localization:
     ```bash
     ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh it
     ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh es
     ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh zh_CN
     ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh en
     ```
6. **Corrupted `settings.ini` Resilience:**
   ```bash
   ./FAT/Test\ Files/Freedesktop/Environment/Test\ environments.sh Corrupted
   xway48   # Verify clean boot with RAM defaults and faulty file untouched on disk
   ./FAT/Test\ Files/Freedesktop/Environment/Test\ environments.sh restore
   ```
