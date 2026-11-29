# 🔊 XWay48 Audio & Timing FAT Verification Kit

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Scope:** Live ear-check & cross-OS parity (`Linux PulseAudio/PipeWire` • `FreeBSD OSS` • `Windows WinMM`)

All reference `.wav` files in this folder are synthesized with the exact same PCM parameters as the XWay48 audio drivers (`44.1 kHz`, **1-channel mono**, `S16LE`, square wave, `2 ms` linear anti-click ramp, amplitude `3200`).

---

## 1. Reference WAV Files

| File | Content | Use For |
| :--- | :--- | :--- |
| `ref_1000hz_backspace.wav` | Single `1000 Hz` tone (`0.10 s`) | Compare against HP 48 `BackSpace` error beep on empty stack |
| `ref_1000hz_rapid_5x.wav` | 5 rapid `1000 Hz` beeps (`0.10 s` + `80 ms` gap) | Check crispness & no stutter/clipping on repeated taps |
| `ref_440hz_tone.wav` | Single `440 Hz` A4 tone (`0.30 s`) | Clean single-note envelope & click-free fade check |
| `ref_rapid_8notes.wav` | 8 rapid ascending notes (`520–1080 Hz`, `70 ms` + `15 ms` gap) | Check fluidity on rapid sequences (especially `pa_simple_drain()` on Linux) |

### Play Reference WAVs
- **Linux (PipeWire / PulseAudio):**
  ```bash
  pw-play "FAT/Test Files/Sounds/ref_1000hz_backspace.wav"
  pw-play "FAT/Test Files/Sounds/ref_1000hz_rapid_5x.wav"
  pw-play "FAT/Test Files/Sounds/ref_440hz_tone.wav"
  pw-play "FAT/Test Files/Sounds/ref_rapid_8notes.wav"
  ```
- **FreeBSD:**
  ```sh
  paplay "FAT/Test Files/Sounds/ref_rapid_8notes.wav"
  # or via OSS:
  sox "FAT/Test Files/Sounds/ref_rapid_8notes.wav" -t oss /dev/dsp
  ```
- **Windows:** double-click any `.wav` file in Explorer (or PowerShell `(New-Object Media.SoundPlayer 'ref_rapid_8notes.wav').PlaySync()`).

---

## 2. HP 48 Commands to Run Inside XWay48 (SX & GX)

> **Windows / Existing RAM Note:** If an older pre-`0.0.4` `ram` state is loaded, run **`File → Warm Reset`** (`Ctrl+R`) once so the HP 48 ROM recalibrates its internal speed constant against the synchronized `8192 Hz` Timer 2. Make sure **`File → Preferences → Throttle CPU (True Speed 1x)`** is **ON** and **`Mute beeper`** is **OFF**.

### Test A — Single & Rapid `BackSpace` Error Beep (~1000 Hz)
1. Ensure the RPL stack is empty (`ON` / `Esc` or `DROP` until empty).
2. Press **`BackSpace`** (`←`) once → compare pitch & clean fade against `ref_1000hz_backspace.wav` (expected: ~`1000 Hz` on SX, ~`1020 Hz` on GX, `0.10 s`, zero clicks).
3. Tap **`BackSpace`** rapidly 5 times in a row → compare fluidity against `ref_1000hz_rapid_5x.wav` (verify zero cuts, zero lag, zero audio buildup).

### Test B — Single `BEEP` Command
Enter on the HP 48 (type directly or paste via `Edit → Paste` / `Ctrl+V` for numbers, then `BEEP`):

```text
440 ENTER 0.3 ENTER BEEP
```

- **Key sequence if typing manually:** `4` `4` `0` `ENTER` `.` `3` `ENTER` `α` `α` `B` `E` `E` `P` `ENTER` (press `Alt` for `α`).
- **Expected:** Clean, steady square wave with soft attack/release, identical pitch across Linux, FreeBSD, and Windows.  
  *(Note: HP 48 ROM's internal `BEEP` timing loop scales against its calibrated Timer 2 constant, so `440 0.3 BEEP` sounds slightly lower than 440 Hz concert pitch — around ~`300–320 Hz` — and must be identical across all 3 OSes.)*

### Test C — Rapid 8-Note Ascending Sequence (Fluidity & `pa_simple_drain()` Check)
Enter and run this short RPL program on the HP 48:

```text
« 1 8 FOR i 440 i 80 * + .07 BEEP NEXT » EVAL
```

- **How to enter quickly on the HP 48:**
  1. Press `Right-Shift` (`]`) + `+` to open `« »`.
  2. Type: `1` `SPC` `8` `SPC` `FOR` `SPC` `i` `SPC` `440` `SPC` `i` `SPC` `80` `SPC` `*` `SPC` `+` `SPC` `.07` `SPC` `BEEP` `SPC` `NEXT`
  3. Press `ENTER` to push the program onto Level 1, then press **`EVAL`** (or save it as `'SND' STO` so you can re-run it anytime with `SND`).
- **What to listen for:**
  - Compare directly against `ref_rapid_8notes.wav`.
  - Verify all 8 notes play cleanly in sequence without audible clicks, cut-off tails, or sluggish extra pauses between notes on Linux (`pa_simple_drain()`), FreeBSD (OSS), and Windows (WinMM).

### Test D — Fast 4-Note Fanfare (Ultra-Short 50 ms Notes)
```text
« 523 .05 BEEP 659 .05 BEEP 784 .05 BEEP 1047 .18 BEEP » EVAL
```

- **What to listen for:** Short `50 ms` notes must never be swallowed or dropped by PipeWire/PulseAudio, OSS, or WinMM, and the final `180 ms` note must ring cleanly to the end.

### Test E — Mute Toggle & Unthrottled Safety
1. Open **`File → Preferences…`** and toggle **`Mute beeper`** ON → press `BackSpace` / run `SND` → verify complete silence (zero pops).
2. Toggle **`Mute beeper`** OFF → verify sound resumes cleanly on the very next beep.

---

## 3. Optional A/B Recording on Linux Host (Linux vs. FreeBSD VM)

Because both native Linux XWay48 and the FreeBSD VM (via VMware ALSA) output to the same host PipeWire sink, you can record both to temporary `.wav` files and listen back-to-back:

```bash
# Find default sink monitor name
MON="$(pactl get-default-sink).monitor"

# 1. Record 4 seconds while running Test C on native Linux XWay48
timeout 4 parecord -d "$MON" --file-format=wav /tmp/xway48_linux.wav

# 2. Record 4 seconds while running Test C on FreeBSD VM XWay48
timeout 4 parecord -d "$MON" --file-format=wav /tmp/xway48_freebsd.wav

# 3. Listen back-to-back
pw-play /tmp/xway48_linux.wav && sleep 0.5 && pw-play /tmp/xway48_freebsd.wav
```

Clean up temporary captures when finished: `rm -f /tmp/xway48_linux.wav /tmp/xway48_freebsd.wav`.
