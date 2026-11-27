# 🛡️ XWay48 Lifetime Master Bug & Defect Register

> **Project:** XWay48 (Native Wayland HP 48SX / HP 48GX Saturn Calculator Emulator based on `x48`)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Scope:** Complete Lifetime Audit — From Inception (`v0.1.0`) Forward  
> **Period:** 2026-11-28 – Present  
> **Standard:** ISA-88 Qualification Standard (Mirrored from WayPlank)  
> **Master Architecture Specifications:** [Documentation/Architecture/README.md](../Documentation/Architecture/README.md), [SATURN_CORE_ENGINE.md](../Documentation/Architecture/SATURN_CORE_ENGINE.md), [HAL_FRONTEND_GTK3.md](../Documentation/Architecture/HAL_FRONTEND_GTK3.md), [HAL_AUDIO_AND_IO.md](../Documentation/Architecture/HAL_AUDIO_AND_IO.md), [HAL_LINUX_BACKEND.md](../Documentation/Architecture/HAL_LINUX_BACKEND.md)

---

## 📊 Lifetime Executive Scoreboard

- **ERA 1 (Pre-FAT Foundation, Core Isolation & First Native Wayland Startup: `v0.1.0` – `v0.4.0`):**
  - **Active Baseline:** `v0.1.0` (Design-Before-Build Documentation Freeze — M0 Ready)
  - **Upstream Baseline Defects Logged (Audit):** **3** open pre-M0 compiler/logic items (`UPSTREAM-001`..`UPSTREAM-003`)
  - **Defects Resolved `[ko->ok]`:** **0** *(tracking starts at M0)*
- **ERA 2 (Multi-Compositor Formal FAT Qualification: `v0.5.0+`):**
  - **Target Platforms:** 3 Linux Wayland Compositors (**KDE Plasma 6 / KWin**, **GNOME Shell / Mutter**, **Labwc / wlroots**) — expandable to FreeBSD & Windows in `v0.6.0+`.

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
1. **Gate 1 (Engineering Build Gate):** `meson` / `builders/linux/BuildDeb.sh` compiles with `0` warnings, passes the Dual-Zone HAL Purity Firewall, and shows `0` `libX11` linkage. Moves items *only* into pending states (`[  ]` or `[ko->test]`).
2. **Gate 2 (Exclusive Human Live Test Gate):** Only the human maintainer certifies `[ok]`, `[ko->ok]`, or `[ko->imp]` across **KWin**, **Mutter**, and **Labwc**.

---

## 🐛 ERA 1 Defect & Remediation Log (`v0.1.0` Baseline Audit)

| ID | Milestone | File(s) | Severity | Status | Description & Planned Remediation |
| :---: | :---: | :--- | :---: | :---: | :--- |
| `UPSTREAM-001` | `v0.1.0` (M0) | `src/romio.c:89` | Bug | `[ko]` | Assignment `else if (four[1] = 0x49)` instead of equality `==` corrupts ROM type detection. Fix to `==` in M0. |
| `UPSTREAM-002` | `v0.1.0` (M0) | `src/serial.c:179-181` | Build Blocker | `[ko]` | Implicit declaration of `grantpt`, `unlockpt`, `ptsname_r` fails under GCC 16 `-std=gnu11`. Add `#define _GNU_SOURCE` in M0. |
| `UPSTREAM-003` | `v0.1.0` (M0) | `src/init.c`, `src/rpl.c`, `src/actions.c` | Warning | `[ko]` | Signed/unsigned pointer mismatches (`-Wpointer-sign`), `-Wdangling-else`, and unused variables on GCC 16. Clean up in M0. |
