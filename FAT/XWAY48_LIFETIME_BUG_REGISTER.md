# 🛡️ XWay48 Lifetime Master Bug & Defect Register

> **Project:** XWay48 (Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator based on `x48`)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Scope:** Complete Lifetime Audit — From Inception (`v0.0.0` M0) Forward  
> **Period:** 2026-11-28 – Present  
> **Standard:** ISA-88 Qualification Standard (Mirrored from WayPlank — 7 Target Platforms)  
> **Master Architecture Specifications:** [Documentation/Architecture/README.md](../Documentation/Architecture/README.md), [SATURN_CORE_ENGINE.md](../Documentation/Architecture/SATURN_CORE_ENGINE.md), [HAL_FRONTEND_GTK3.md](../Documentation/Architecture/HAL_FRONTEND_GTK3.md), [HAL_AUDIO_AND_IO.md](../Documentation/Architecture/HAL_AUDIO_AND_IO.md), [HAL_LINUX_BACKEND.md](../Documentation/Architecture/HAL_LINUX_BACKEND.md), [HAL_BSD_BACKEND.md](../Documentation/Architecture/HAL_BSD_BACKEND.md), [HAL_WINDOWS_BACKEND.md](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md)

---

## 📊 Lifetime Executive Scoreboard

- **ERA 1 (Architecture Freeze, Core Isolation, 3-OS HAL Bring-Up & Smoke Testing: `v0.0.0` – `v0.0.3`):**
  - **Active Baseline:** `v0.0.3` (`M3` — 4-Contract C11 HAL, Modular Vala GTK3 UI, 200 Hz PI-DPLL & 3-OS Deliverables)
  - **Pre-FAT Engineering & Upstream Defects Logged:** **13** (`UPSTREAM-001`..`UPSTREAM-003`, `CORE-001`..`CORE-004`, `FE-001`..`FE-002`, `WIN-001`..`WIN-004`)
  - **Engineering Remediations Built & Smoke-Verified (`[ko->test]` awaiting formal 7-platform FAT Gate 2):** **13** (`0` open blockers)
- **ERA 2 (Formal 7-Platform ISA-88 FAT Qualification: `v0.0.3` / M4):**
  - **Target Platforms (7):** FreeBSD 14.x/15.x (`GNOME`, `KDE Plasma 6`, `Labwc`), Windows (`7 ⟷ 11+` Zero-DLL), Linux (`GNOME`, `KDE Plasma 6`, `Labwc`)
  - **Active FAT Protocol:** [`FAT/2026-11-28 FAT 0.0.3.txt`](2026-11-28%20FAT%200.0.3.txt) (`140` tests `[  ]` pending human live Gate 2 sign-off)

---

## 🧭 ISA-88 Qualification SOP, MOC & FAT State Machine

All code changes, bug remediations, and architectural milestones follow the 7-state ISA-88 Qualification FSM:
- **`[  ]`** Open / Pending Test Gate (new test or MOC-invalidated `[ok]`)
- **`[ok]`** Qualified Clean (passed live human Gate 2)
- **`[ko]`** Open Non-Conformance / Defect
- **`[ko->test]`** Remediation Built (Gate 1 build/firewall green; awaiting human Gate 2 re-test)
- **`[ko->ok]`** Remediation Verified / Defect Squashed (indelible audit trail)
- **`[ko->imp]`** Verified Functional with Minor Polish Pending
- **`[NA]`** Not Applicable / Deferred Scope

**Two-Gate Separation:**
1. **Gate 1 (Engineering Build Gate):** Canonical builders (`BuildDeb.sh`, `BuildRpm.sh`, `BuildPkg.sh`, `BuildNsis.sh`) compile with `0` warnings and pass all **6 HAL Purity Firewall Gates** (`0` `libX11` on Linux/FreeBSD, Zero-DLL allowlist on Windows). Moves items *only* into pending states (`[  ]` or `[ko->test]`).
2. **Gate 2 (Exclusive Human Live Test Gate):** Only the human maintainer certifies `[ok]`, `[ko->ok]`, or `[ko->imp]` across all 7 target platforms.

---

## 🐛 ERA 1 Defect & Remediation Log (`v0.0.0` – `v0.0.3`)

| ID | Milestone | File(s) | Severity | Status | Description & Engineering Remediation |
| :---: | :---: | :--- | :---: | :---: | :--- |
| `UPSTREAM-001` | `v0.0.1` (M1) | `src/romio.c:89` | Bug | `[ko->test]` | Assignment `four[1] = 0x49` instead of `==` corrupted ROM detection. Fixed to `==`. |
| `UPSTREAM-002` | `v0.0.1` (M1) | `src/serial.c` | Build Blocker | `[ko->test]` | Implicit `grantpt`/`unlockpt`/`ptsname_r` under GCC 16 `-std=gnu11`. Isolated into `hal/{Linux,BSD,Windows}/serial_*.c`. |
| `UPSTREAM-003` | `v0.0.1` (M1) | `src/{init,rpl,actions,register,debugger}.c` | Warning / Portability | `[ko->test]` | GCC 16 & Clang warnings, `#ifdef __FuntionProto__` typo, and POSIX `fcntl`/`read` in `debugger.c`. Fixed to ISO C11 (`fgets`, `"%s"`). |
| `CORE-001` | `v0.0.1` / `v0.0.3` | `src/{timer,actions,emulate}.c` | High | `[ko->test]` | 1994 50× fast-clock & T1/T2 drift bugs. Fixed `set_t1` invariant, 8192 Hz wall-clock lock, and 200 Hz PI-DPLL (live smoke: `0.0 s` drift). |
| `CORE-002` | `v0.0.1` (M1) | `src/init.c` | High | `[ko->test]` | State version header collision broke classic `x48` saves. Decoupled `X48_STATE_VER = 0.6.4` from app `VERSION`. |
| `CORE-003` | `v0.0.1` (M1) | `src/memory.c` | Crash | `[ko->test]` | NULL dereference on `saturn.port1`/`port2` during `--initialize` cold boot. Added NULL-guards across all SX/GX paths. |
| `CORE-004` | `v0.0.3` (M3) | `builders/{linux,bsd}/` | Packaging | `[ko->test]` | Debian/RPM/pkg conflict on `/usr/bin/checkrom` with classic `x48`. Namespaced packaged CLI tools to `xway48-{checkrom,dump2rom,mkcard}`. |
| `FE-001` | `v0.0.3` (M3) | `src/frontend/gtk3/{XWay48Frontend.vala,x48_faceplate_data.c}` | High | `[ko->test]` | GTK3 Wayland frameless mode ignored `set_decorated(false)` under KWin with `libgtk-nocsd.so.0`. Fixed via official `gdk_wayland_window_announce_csd/ssd()`. |
| `FE-002` | `v0.0.3` (M3) | `src/frontend/gtk3/XWay48Frontend.vala` | Medium | `[ko->test]` | Competing async `window.resize()` caused Wayland drag jitter. Replaced with native `MIN_SIZE \| ASPECT` geometry hints. |
| `WIN-001` | `v0.0.3` (M3) | `src/{romio,init,dump2rom,mkcard}.c` | Critical (Win32) | `[ko->test]` | Text-mode `fopen("r"/"w")` truncated/corrupted binary ROM/RAM files on Win32 CRT + leaked `FILE *fp` locked `ram`. Switched to `"rb"/"wb"` + `fclose(fp)`. |
| `WIN-002` | `v0.0.3` (M3) | `hal/Windows/runtime_win32.c` | Critical (Win32) | `[ko->test]` | GLib `Process.spawn_sync` failed (`gspawn-win64-helper.exe` missing in Zero-DLL monolith) and `CreateProcessA`/`powershell.exe` triggered AV heuristics. Replaced with in-process `WinHTTP` + `zlib` ZIP extraction (zero child processes). |
| `WIN-003` | `v0.0.3` (M3) | `src/frontend/gtk3/XWay48Frontend.vala` | High (Win32) | `[ko->test]` | Combining `GDK_HINT_MAX_SIZE` + `GDK_HINT_ASPECT` collapsed Maximize to `240×483` in Win32 `WM_GETMINMAXINFO`. Removed `MAX_SIZE` (smoke-verified fixed on Win 11). |
| `WIN-004` | `v0.0.3` (M3) | `hal/Windows/{xway48.rc,xway48.manifest}`, `x48_faceplate_data.c`, `builders/windows/BuildNsis.sh` | Medium (Win32) | `[ko->test]` | Missing Windows PE icon/manifest, About dialog icon, and NSIS `lzma`/`taskkill` AV triggers. Added Per-Monitor V2 manifest, 7-res `xway48.ico`, Cairo in-memory `set_icon_list`, `SetCompressor zlib`, and removed `taskkill /F`. |
