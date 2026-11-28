# 😈 XWay48 FreeBSD FAT Cheatsheet (KWin • Mutter • Labwc)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026

## 1. Install & Verify Native FreeBSD Purity
```sh
sudo pkg add -f build/bsd/xway48-0.0.3.pkg
readelf -d /usr/local/bin/xway48 | grep -E 'libX11|libXext' && echo "FAIL" || echo "PASS: 0 X11"
```

## 2. FreeBSD-Specific Verification
1. **Native OSS Audio (`/dev/dsp`):** Trigger HP 48 key beep / `440 .2 BEEP` → verify clean low-latency OSS tone with zero PulseAudio dependency.
2. **Wayland Native (KWin / Mutter / Labwc):** Verify crisp `NEAREST` LCD rendering, HiDPI scaling, frameless toggle (right-click LCD), and Maximize/Restore.
3. **8-Language Embedded Localization:**
   ```sh
   ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh it
   ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh de
   ./FAT/Test\ Files/Freedesktop/Localization/switch_lang.sh en
   ```
4. **Embedded User Guide (`Help → User Guide…`):** Verify browser opens `<cache>/xway48/xway48_user_guide.html` cleanly.
5. **Corrupted `settings.ini` Resilience:**
   ```sh
   ./FAT/Test\ Files/Freedesktop/Environment/Test\ environments.sh Corrupted
   xway48
   ./FAT/Test\ Files/Freedesktop/Environment/Test\ environments.sh restore
   ```
