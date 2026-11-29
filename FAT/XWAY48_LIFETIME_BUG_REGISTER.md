# 🛡️ XWay48 Lifetime Master Bug & Defect Register

> **Project:** XWay48 (Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator based on `x48`)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Scope:** Complete Lifetime Audit — From Inception (`v0.0.0` M0) Forward  
> **Period:** 2026-11-28 – Present  
> **Standard:** ISA-88 Qualification Standard (7 Target Platforms: 3 FreeBSD + 1 Windows + 3 Linux)  
> **Master Architecture Specifications:** [Documentation/Architecture/README.md](../Documentation/Architecture/README.md), [SATURN_CORE_ENGINE.md](../Documentation/Architecture/SATURN_CORE_ENGINE.md), [HAL_FRONTEND_GTK3.md](../Documentation/Architecture/HAL_FRONTEND_GTK3.md), [HAL_AUDIO_AND_IO.md](../Documentation/Architecture/HAL_AUDIO_AND_IO.md), [HAL_LINUX_BACKEND.md](../Documentation/Architecture/HAL_LINUX_BACKEND.md), [HAL_BSD_BACKEND.md](../Documentation/Architecture/HAL_BSD_BACKEND.md) & [HAL_WINDOWS_BACKEND.md](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md)

---

## 📊 Lifetime Executive Scoreboard

* **ERA 1 (Pre-FAT Bring-Up & 3-Zone HAL Foundation: `v0.0.0` – `v0.0.3`):**
  - **Milestones:** 4 (`v0.0.0` M0 Architecture Freeze, `v0.0.1` M1 Core Isolation, `v0.0.2` M2 49-Button Faceplate, `v0.0.3` M3 4-Contract HAL & 3-OS Builders)
  - **Unique Defects Resolved (`1:1`):** **21** `[ko->ok]` (`6` verified in [`PRE-FAT 0.0.1`](2026-11-28%20PRE-FAT%200.0.1.txt) + `4` verified in [`PRE-FAT 0.0.2`](2026-11-28%20PRE-FAT%200.0.2.txt) + `11` M3 bring-up defects formally carried into live 7-platform verification in `FAT 0.0.4` because [`FAT 0.0.3`](2026-11-28%20FAT%200.0.3.txt) closed `161 [NA]`)
  - **Pre-FAT Bring-Up Verifications:** **15** tests (`5 [ok]` + **`10 [ko->ok]`** `1:1` on KWin Wayland)
* **ERA 2 (Alpha Finalization `v0.0.4` / M4 — First Full 7-Platform ISA-88 Live FAT):**
  - **Milestone:** [`FAT/2026-11-29 FAT 0.0.4.txt`](2026-11-29%20FAT%200.0.4.txt) — **`CONCLUDED & FROZEN — 175/175 = 100.0% QUALIFIED`** across **7 platforms** (3 FreeBSD + 1 Windows + 3 Linux)
  - **Unique Defects Logged in `v0.0.4`:** **20** (**`19 [ko->ok]` Squashed** + **`1 [ko->imp]`** `V004-EE-001` minor polish deferred to Beta 2)
  - **Multi-Platform FAT Test Verifications in `v0.0.4`:** **`83 [ok]`** + **`85 [ko->ok]`** across **`14` unique FAT test IDs** (`0.2, 1.1, 1.2, 1.3, 1.6, 2.2, 2.5, 3.2, 3.3, 4.2, 4.3, 4.5, 5.1, 5.2` — Core/shared UI verified `×7`, Wayland `4.2` `×6`, Win32 `1.3` & `4.3` `×1`; covering all `30` unique `v0.0.3`+`v0.0.4` defects documented `1:1` below, with aggregated functional tests explicitly under tester responsibility) + **`7 [ko->imp]`** on `4.1` (`V004-EE-001` `×7`) + `0 [ko]`
* **ERA 3 (Public Beta Era — Active `v0.1.0` Public Beta 1):**
  - **Active FAT:** [`FAT/2026-11-29 FAT 0.1.0.txt`](2026-11-29%20FAT%200.1.0.txt) — Phase B cut across **7 platforms**: **`168 [ok]`** consolidated untouched per Phase B.1 (`83 + 85`) + **`7 [ko->test]`** Phase B.3 carry-over on `4.1` (`V004-EE-001`, deferred to Beta 2 / `v0.2.0`), `0 [  ]`, `0 [ko]`
* **GRAND TOTAL ACROSS LIFETIME (`v0.0.0` – `v0.1.0`, ZERO DOUBLE COUNTING):**
  - **Total Unique Bugs Tracked (`1:1`):** **41** (**`40 [ko->ok]` Squashed** [`6 + 4 + 11 + 19`] | **`1 [ko->imp]`** Minor Polish Deferred to Beta 2 | **`0 [ko]`** Open Blockers)
  - **Total Multi-Platform FAT `[ko->ok]` Verification Instances:** **95** (`6` in `PRE-FAT 0.0.1` + `4` in `PRE-FAT 0.0.2` + `85` across `14` unique FAT IDs in `FAT 0.0.4`) + **7 `[ko->imp]`** instances on `4.1` (`V004-EE-001`)

---

## 🧭 ISA-88 Qualification SOP, Management of Change (MOC) & FAT State Machine (Contributor Guide)

To guarantee zero silent regressions across Wayland compositors and operating-system backends, all code contributions, bug remediations, and architectural refactorings in XWay48 are governed by a formal **ISA-88 Factory Acceptance Test (FAT)** and **Management of Change (MOC)** protocol.

### 1. Seven-Step Engineering & Contribution SOP

Every non-trivial bugfix, feature, or refactoring follows seven sequential gates:

1. **Forensic Audit & Anti-Regression Cross-Check:** Inspect Saturn core call graphs, HAL contracts, and compositor/OS interactions *before* modifying code. Cross-check [`CONTRIBUTING.md`](../CONTRIBUTING.md), [`Changelogs/`](../Changelogs/), and this Lifetime Bug Register to guarantee every historic fix invariant remains intact.
2. **Three-Tier HAL Change Classification & Plan:** Classify every change honestly under [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md):
   - **Tier 1 — Pure Core / UI (`Zone 1` or `Zone 3A`, HAL-Neutral):** Saturn CPU/MMU/LCD/timer logic (`src/core/`, `src/*.c`), faceplate rendering math, localization, and pure GTK3/Cairo/PangoCairo UI (`src/frontend/gtk3/`) with zero OS driver or compositor-specific dependency.
   - **Tier 2 — Core / UI HAL-Consumer (`Zone 1` / `Zone 3A` consuming `Zone 2`):** Portable logic consuming existing C11 contracts (`hal/Interfaces/x48_{display,audio,serial,runtime}_hal.h`) with **zero driver edits**; verify contract availability and graceful degradation across **Linux** (`KWin`, `Mutter`, `Labwc`), **FreeBSD** (`KWin`, `Mutter`, `Labwc`), and **Windows (`7 ⟷ 11+`)**.
   - **Tier 3 — True HAL / OS Driver Modification (`Zone 2` Contracts or `Zone 3B/3C/3D` Drivers):** Touches `hal/Interfaces/*`, `hal/Linux/*`, `hal/BSD/*`, or `hal/Windows/*`; requires an explicit **Multi-OS / Multi-Compositor Contract Matrix** (`Linux` + `FreeBSD` + `Windows`) before implementation.
3. **Maintainer Approval Gate:** Present the file-level change plan, HAL tier classification, and affected `FAT` test IDs before landing structural changes.
4. **Layered Implementation & Zone Purity:** Implement in strict discrete layers (`Zone 3B/3C/3D` OS Drivers → `Zone 2` Frozen Pure C11 Boundary Translators → `Zone 1` Agnostic Saturn Core / `Zone 3A` Shared Vala GTK3 UI). Never leak X11 headers, GTK/Cairo/OS driver headers into `Zone 1` (`src/core/`), or `#ifdef _WIN32`/`__FreeBSD__` into `Zone 3A` (`src/frontend/gtk3/`). All interaction with the Saturn core MUST use deterministic hardware handshakes (zero wall-clock or sleep timers).
5. **Atomic Packaging & Firewall Build Gate (`Gate 1`):** Build sequentially (never concurrently) via the non-interactive full-package builders under `builders/{linux,bsd,windows}/`:
   ```bash
   XWAY48_NO_PROMPT=1 ./builders/linux/BuildDeb.sh
   XWAY48_NO_PROMPT=1 ./builders/linux/BuildRpm.sh
   ./builders/windows/BuildNsis.sh
   # Native FreeBSD 14.x/15.x / GhostBSD:
   ./builders/bsd/BuildPkg.sh
   ```
   Every build must pass the automated **6-Gate Dual-Zone HAL Purity Firewall** (`0` X11/Zone leaks, `0` direct `libX11`/`libXext`, evergreen stock Windows OS DLLs only), compile with **zero warnings and zero errors**, embed all `GResource` assets (9 languages + offline User Guide + 58 PNG figures) atomically, and preserve translations in `po/generate_translations.py`.
6. **Live Multi-Platform Human Test Gate (`Gate 2`):** Live interactive verification across target platforms (**FreeBSD GNOME/KDE/Labwc**, **Windows `7 ⟷ 11+`**, **Linux GNOME/KDE/Labwc**). Automated checks or synthetic tests qualify code to *enter* the Test Gate (`[  ]` or `[ko->test]`), **never** to bypass human sign-off.
7. **4-Way Atomic Documentation Synchronization:** Synchronize the active `FAT/YYYY-MM-DD FAT X.X.X.txt`, [`FAT/Template/FAT Template.txt`](Template/FAT%20Template.txt), this `XWAY48_LIFETIME_BUG_REGISTER.md`, and [`README.md`](../README.md) in the same atomic closeout step.

---

### 2. Management of Change (MOC) Governance for Structural Refactorings

Large architectural migrations (such as `MOC-0.0.1-HAL-001` establishing the 3-Zone Dichotomic C11 HAL, `MOC-0.0.4-ARCH-002` monolithic `GResource` i18n/offline User Guide & per-ROM RAM slots, and `MOC-0.0.4-TIME-001` unified 500 Hz synchronized Saturn clock & pure-mono 3-OS audio) execute under a formal **MOC Control Number** split into sequential **Moves / Sub-Gates** (`Move 1` → `Move 2` → `Move 3` → `Move 4`):

- **Per-Move Checkpoints & Parity Oracles:** Each Move requires clean 3-OS builds (`BuildDeb.sh`, `BuildRpm.sh`, `BuildPkg.sh`, `BuildNsis.sh`), automated **6-Gate HAL Purity Firewall** verification (`0` leaks, `0` warnings), live multi-platform smoke verification (including 4-WAV audio comparison and ROM state parity), and an immutable Git checkpoint before the next Move begins.
- **Mandatory MOC Test Invalidation Rule:** Whenever an MOC Move or contributor PR modifies code, contracts, or shared dependencies backing a previously qualified test point:
  - Any **`[ok]`** test point touching the modified subsystem **MUST immediately reset to `[  ]`** (`[ok] -> [  ]`).
  - Any **`[ko->ok]`** or **`[ko->imp]`** test point within the active milestone whose code is modified again **MUST immediately transition to `[ko->test]`** (`{[ko->ok], [ko->imp]} -> [ko->test]`), mandating a fresh human re-test while preserving the milestone's indelible `ko->` defect trail.

---

### 3. The Dual-Phase ISA-88 FAT Finite State Machine (7 Canonical States)

Every test item in `FAT/*.txt` occupies exactly one of **7 canonical states**, governed by two strict gates (**Gate 1: Engineering Build Gate** vs. **Gate 2: Human Live Multi-Platform Test Gate**):

| Token | State Name | Gate Owner | Meaning & Governance Rule |
| :---: | :--- | :---: | :--- |
| **`[  ]`** | **Pending Test Gate** | Enters via Gate 1 | Open / unverified test point (new milestone feature, or prior `[ok]` baseline invalidated by code / MOC modification). |
| **`[ok]`** | **Qualified Clean** | **Human Only (Gate 2)** | Passed live human multi-platform testing cleanly (`[  ] -> [ok]`), or consolidated untouched from the prior release (`Phase B.1`). |
| **`[ko]`** | **Non-Conformance (Open)** | **Human / Audit** | Defect detected (`[  ] -> [ko]`, live regression `[ok] -> [ko]`, or rejected remediation `[ko->test] -> [ko]`). |
| **`[ko->test]`** | **Pending Re-Test Gate** | Enters via Gate 1 | Remediation built & packaged (`builders/*/Build*.sh`), or Phase B.3 carry-over from `[ko->imp]`, awaiting live human re-test (`Gate 2`). Never skipped. |
| **`[ko->ok]`** | **Defect Squashed** | **Human Only (Gate 2)** | Remediation verified live on re-test (`[ko->test] -> [ko->ok]`). **Indelible for the entire milestone** (never overwritten as `[ok]`). |
| **`[ko->imp]`** | **Verified (Minor Polish)** | **Human Only (Gate 2)** | Core defect resolved on re-test (`[ko->test] -> [ko->imp]`), minor non-blocking UX/code polish noted; follow-up code or next-milestone cut re-enters `[ko->test]`. |
| **`[NA]`** | **Protocol Limitation / Deferred** | **Maintainer** | Structural compositor/OS protocol ceiling or formally deferred scope. |

#### Phase A — Intra-Milestone & Active MOC State Diagram

```mermaid
stateDiagram-v2
    direction LR
    state "[  ] Pending Test Gate" as PENDING
    state "[ok] Qualified Clean" as OK
    state "[ko] Defect Open" as KO
    state "[ko->test] Pending Re-Test Gate" as KOTEST
    state "[ko->ok] Defect Squashed" as KOOK
    state "[ko->imp] Verified (Minor Polish)" as KOIMP
    state "[NA] Protocol Limitation" as NA

    [*] --> PENDING : New Feature or Phase B.2 MOC Reset
    [*] --> OK : Phase B.1 Untouched Baseline
    [*] --> NA : Protocol Ceiling or Deferred Scope

    PENDING --> OK : Gate 2 Human Test PASS
    PENDING --> KO : Gate 2 Human Test FAIL

    OK --> PENDING : Gate 1 Code or MOC Modification
    OK --> KO : Live Regression Detected

    KO --> KOTEST : Gate 1 Fix Built (builders/*/Build*.sh)

    KOTEST --> KOOK : Gate 2 Human Re-Test PASS
    KOTEST --> KOIMP : Gate 2 Re-Test PASS (Polish Queued)
    KOTEST --> KO : Gate 2 Human Re-Test FAIL

    KOOK --> KOTEST : Gate 1 Subsequent Code/MOC Touch
    KOIMP --> KOTEST : Gate 1 Polish Fix Built (builders/*/Build*.sh)

    NA --> PENDING : Protocol or Feature Support Added
```

#### Phase B — Inter-Milestone Release Transition Matrix (`Release N` → `Release N+1`)

When cutting the formal FAT protocol for a new milestone, every prior test point transitions by strict deterministic rules:

1. **Phase B.1 — Untouched Baseline Consolidation (`Zero Code/Contract Touch`):**
   - `{[ok], [ko->ok]}` (previous) —*(Zero Code / HAL / Core Touch)*→ **`[ok]`** (new)
2. **Phase B.2 — MOC / Regression Risk Reset Guard (`Code Touched or Any Doubt`):**
   - `{[ok], [ko->ok]}` (previous) —*(Code / HAL / Core Touched or Doubt)*→ **`[  ]`** (new)
3. **Phase B.3 — Unresolved, Polish & Protocol-Limitation Carry-Over:**
   - `[ko]` (previous) → **`[ko]`** (new) *(or **`[ko->test]`** once remediated — never silently reset to `[  ]`)*
   - `{[ko->test], [ko->imp]}` (previous) → **`[ko->test]`** (new) *(must clear live human Re-Test Gate)*
   - `[NA]` (previous) → **`[NA]`** (new) *(unless protocol/feature support was added → **`[  ]`**)*

#### Phase C — Exclusive Maintainer Sign-Off & Release Closeout Invariant

- **Exclusive Human Sign-Off:** Contributors and automated tools may prepare code and enter Gate 1 states (`[  ]`, `[ko->test]`), but **only the human maintainer** executes Gate 2 live multi-platform qualification and certifies `[ok]`, `[ko->ok]`, or `[ko->imp]`.
- **Release Closeout Gate:** No milestone release can be frozen while any test point remains unverified (and every `FAT/*.txt` protocol line must remain strictly `≤ 88` columns):
  - **`Count([  ]) = 0  ∧  Count([ko->test]) = 0  ∧  Count([ko]) = 0`**

---

## 🗓️ Historical Milestone Qualification Matrix

| Milestone | Date | Scope & Focus | FAT Points | Unique Bugs (`ko->ok`) | FAT Verifications (`ko->ok`) | Polish (`ko->imp`) | Open (`ko`) |
| :--- | :---: | :--- | :---: | :---: | :---: | :---: | :---: |
| **`v0.0.0` (M0)** | 2026-11-28 | Master Architecture Freeze (7 Specs) | Pre-FAT | 0 | 0 | 0 | 0 |
| **`v0.0.1` (M1)** | 2026-11-28 | Core Isolation (`libx48core.a`), First Wayland LCD | [`PRE-FAT 0.0.1`](2026-11-28%20PRE-FAT%200.0.1.txt) (`8/8`) | 6 | 6 (`6` IDs `1:1`) | 0 | 0 |
| **`v0.0.2` (M2)** | 2026-11-28 | 49-Button Vector Faceplate, PangoCairo, HiDPI | [`PRE-FAT 0.0.2`](2026-11-28%20PRE-FAT%200.0.2.txt) (`7/7`) | 4 | 4 (`4` IDs `1:1`) | 0 | 0 |
| **`v0.0.3` (M3)** | 2026-11-28 | 4-Contract C11 HAL, Frameless, 3-OS Builders | [`FAT 0.0.3`](2026-11-28%20FAT%200.0.3.txt) (`161 [NA]`*) | 11* | 0 *(ver. in `0.0.4`)* | 0 | 0 |
| **`v0.0.4` (M4)** | 2026-11-29 | 500 Hz Clock, Pure-Mono Audio, Zero-Timer Paste, 7-OS FAT | [`FAT 0.0.4`](2026-11-29%20FAT%200.0.4.txt) (`175/175`) | **19** *(+11 M3 = 30 ver.)* | **85** (`14` IDs) | **1** (`7` inst., `4.1`) | 0 |
| **`v0.1.0` (Beta 1)** | 2026-11-29 | Public Beta 1 Cut (`168 [ok]` + `7 [ko->test]` Phase B.3) | [`FAT 0.1.0`](2026-11-29%20FAT%200.1.0.txt) (`175` Active) | 0 | 0 | 0 *(1 carry-over)* | 0 |
| **TOTAL** | **All Eras** | **6 Milestones (`v0.0.0` – `v0.1.0`)** | **365 Executed / 161 NA** | **40** | **95** | **1** (`7` inst.) | **0** |

*\*`FAT 0.0.3` closed as `CONCLUDED & FROZEN` (`161 [NA]`); its `11` unique bring-up defects were formally verified live across all 7 platforms in `FAT 0.0.4` alongside the `19` unique `v0.0.4` defects (zero double counting).*

---

## 🖥️ 7-Platform Qualification Breakdown (`v0.0.4` — CONCLUDED & FROZEN `100.0%` ➔ Promoted to `v0.1.0` Beta 1)

| # | Platform / OS & Compositor Backend | `0.1` Crashes | Qualified `[ok]` | Verified `[ko->ok]` | Polish `[ko->imp]` | `[NA]` | Open `[ko]` | Final Result (`v0.0.4`) |
| :-: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | **FreeBSD — GNOME Shell (`Mutter` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 2 | **FreeBSD — KDE Plasma 6 (`KWin` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 3 | **FreeBSD — Labwc (`wlroots` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 4 | **Windows (`Win32 / DWM`, `7 ⟷ 11+`)** | `[ok]` | **11** | **13** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 5 | **Linux — GNOME Shell (`Mutter` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 6 | **Linux — KDE Plasma 6 (`KWin` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| 7 | **Linux — Labwc (`wlroots` Backend)** | `[ok]` | **12** | **12** | **1** (`4.1`) | 0 | 0 | **`25 / 25` (`100.0%`)** |
| — | **TOTAL (`175` Defined / `175` Applicable — 7 Platforms)** | **7 `[ok]`** | **`83`** | **`85` (`14` unique FAT IDs)** | **`7` (`1` unique FAT ID: `4.1`)** | **0** | **0** | **`175 / 175` (`100.0%`)** |

*Rule of Multi-Platform Verification: Every Core (`Zone 1`) and shared GTK3 UI (`Zone 3A`) fix is verified across all **7 platforms** (`×7`), while OS/protocol-specific fixes are recorded on their affected platforms (`4.2` Wayland Frameless `×6` Unix; `1.3` Win32 binary `fopen` & `4.3` Win32 `MAX_SIZE` `×1` Windows). Aggregated functional test IDs (e.g. `5.1 Audio`, `5.2 Clipboard Paste`) are executed under tester responsibility, with every individual defect documented `1:1` below. Phase B cut to active `v0.1.0` ([`FAT/2026-11-29 FAT 0.1.0.txt`](2026-11-29%20FAT%200.1.0.txt)): **`168 [ok]`** (`83 + 85`, Phase B.1) + **`7 [ko->test]`** (`4.1` `V004-EE-001`, Phase B.3 deferred to Beta 2).*

---

## 🧩 Defect Classification by Subsystem (`41` Unique Lifetime Defects: `40 [ko->ok]` + `1 [ko->imp]`)

| # | Subsystem / Functional Area | Unique Defects | Squashed `[ko->ok]` | Polish `[ko->imp]` | Open `[ko]` |
| :-: | :--- | :---: | :---: | :---: | :---: |
| 1 | **Saturn Core, MMU, 500 Hz Clock & Timers** | **9** | 9 | 0 | 0 |
| 2 | **Faceplate Rendering, Keyboard, Input Safety & Showcase** | **5** | 4 | 1 (`V004-EE-001`) | 0 |
| 3 | **Windowing, Frameless Wayland, Global Menu & Resize** | **5** | 5 | 0 | 0 |
| 4 | **ROM Manager, Per-ROM RAM Slots, Binary I/O & Single-Instance** | **5** | 5 | 0 | 0 |
| 5 | **Pure-Mono 3-OS Audio Beeper** | **4** | 4 | 0 | 0 |
| 6 | **Zero-Timer Clipboard Paste (`KEYSTATE`/`KEYBUFFER`)** | **6** | 6 | 0 | 0 |
| 7 | **Serial HAL, 3-OS Packaging, Windows Integration & Embedded Docs** | **7** | 7 | 0 | 0 |
| — | **GRAND TOTAL (ALL SUBSYSTEMS)** | **41** | **40** | **1** | **0** |

### 1. Saturn Core, MMU, 500 Hz Clock & Timers (9 Bugs)
- `UPSTREAM-001` (`v0.0.1` / `PRE-FAT 0.2`) — ROM header magic check assignment `=` instead of `==` (`src/romio.c:89`)
- `UPSTREAM-003` (`v0.0.1` / `PRE-FAT 0.3`) — GCC 16 / Clang warnings, `__FuntionProto__` typo & POSIX `fcntl`/`read` in `src/debugger.c`
- `CORE-001` (`v0.0.1` / `PRE-FAT 1.3`) — Historic 50× fast-clock bug from overwriting `set_t1` (`src/{timer,actions}.c`)
- `CORE-002` (`v0.0.1` / `PRE-FAT 1.1`) — State header version collision breaking classic `x48` `0.6.4` save files (`src/init.c`)
- `CORE-003` (`v0.0.1` / `PRE-FAT 0.1`) — Cold-boot NULL dereference crash/zombie on `saturn.port1`/`port2` (`src/memory.c`)
- `V003-PLL-001` (`v0.0.3` / `FAT 2.5`) — Unthrottled active CPU speed; introduced sleep-controlled PI-DPLL (`src/emulate.c`)
- `V004-TIME-001` (`v0.0.4` / `FAT 2.5`) — Disjoint Saturn/T2/Audio/PLL clocks; unified `saturn_clock_ns` + 500 Hz (`T = 2 ms`) PI-DPLL (`MOC-0.0.4-TIME-001`)
- `V004-TIME-002` (`v0.0.4` / `FAT 2.5`) — 32-bit `long` overflow risk on Win64 LLP64 in `timer.c`; migrated to `uint64_t`/`int32_t` + QPC wall clock
- `V004-TIME-003` (`v0.0.4` / `FAT 2.2`) — `ALPHA`/`BUSY` annunciators lagging on `SHUTDN` entry; flushed `ann_touched` + LCD before wait

### 2. Faceplate Rendering, Keyboard, Input Safety & Showcase (5 Bugs)
- `FE-KBD-001` (`v0.0.2` / `PRE-FAT 2.1`) — `F6` ignored & `Shift+=` broken on international layouts; designed Smart Hybrid Keyboard
- `FE-SYM-001` (`v0.0.2` / `PRE-FAT 1.2`) — Cairo toy `show_text()` broke Unicode math/arrow legends; migrated to PangoCairo
- `FE-COLOR-001` (`v0.0.3` / `FAT 3.2`) — Washed-out faceplate/key contrast on Windows; refined 3D sculpted SX/GX palette
- `V004-INPUT-001` (`v0.0.4` / `FAT 3.3`) — Held keys/shifts sticking across `Alt+Tab` or pre-paste; added `x48_core_release_all_keys()`
- `V004-EE-001` (`v0.0.4` / `FAT 4.1`, **`[ko->imp]`** → Beta 2) — Refactored legacy `Timeout.add` showcase to zero-timer `DemoLine[]` on `KEYSTATE`/`KEYBUFFER` (`7 FREEZE`, Turbo plot + `PVIEW 2 WAIT`, instant click/key interrupt + RAM restore); minor polish for act pauses & plot flicker deferred to Beta 2 (`v0.2.0`)

### 3. Windowing, Frameless Wayland, Global Menu & Resize (5 Bugs)
- `FE-001` (`v0.0.3` / `FAT 4.2`, ×6 Unix) — Wayland frameless ignored `set_decorated(false)` under KWin `libgtk-nocsd`; fixed via `gdk_wayland_window_announce_csd/ssd()`
- `FE-002` (`v0.0.2` / `PRE-FAT 3.1`) — Async `window.resize()` in `configure-event` caused shrinking loop & jitter; replaced with `MIN_SIZE | ASPECT`
- `FE-003` (`v0.0.2` / `PRE-FAT 3.2`) — Maximize/Restore forgot pre-maximize geometry on Wayland; ignored maximized frames on capture
- `FE-MENU-001` (`v0.0.3` / `FAT 4.1`) — 3-dot popover did not integrate with Global Menu; replaced with native `Gtk.Application` + `GLib.Menu`
- `WIN-003` (`v0.0.3` / `FAT 4.3`, ×1 Windows) — Combining `GDK_HINT_MAX_SIZE` + `ASPECT` collapsed Win32 Maximize to `240×483`; removed `MAX_SIZE`

### 4. ROM Manager, Per-ROM RAM Slots, Binary I/O & Single-Instance (5 Bugs)
- `WIN-001` (`v0.0.3` / `FAT 1.3`, ×1 Windows) — Text-mode `fopen("r"/"w")` truncated binary ROM/RAM & leaked `FILE*` lock on Win32 CRT; switched to `"rb"/"wb"` + `fclose()`
- `WIN-002` (`v0.0.3` / `FAT 1.1`, ×1 Windows) — `Process.spawn_sync` (`gspawn-win64-helper.exe`) & `CreateProcessA`/`powershell.exe` AV triggers; replaced with in-process `WinHTTP` + `zlib`
- `V004-ROM-001` (`v0.0.3` / `FAT 1.1`) — Residual ROM discovery bypassed First-Run Setup Wizard; isolated `<data_dir>/roms/` + Wizard
- `V004-ROM-002` (`v0.0.4` / `FAT 1.2`) — Switching `HP 48SX ↔ HP 48GX` overwrote shared flat RAM dir; added FNV-1a hashed per-ROM `states/` slots
- `V004-LOCK-001` (`v0.0.4` / `FAT 1.6`) — Concurrent second launch risked RAM corruption; added kernel `flock` / `CreateMutexW` single-instance lock

### 5. Pure-Mono 3-OS Audio Beeper (4 Bugs)
- `V004-AUD-001` (`v0.0.4` / `FAT 5.1`) — Beeper tones on Linux PipeWire/PulseAudio truncated early; added `x48_hal_audio_end_note()` flush on `SHUTDN`
- `V004-AUD-002` (`v0.0.4` / `FAT 5.1`) — Slow amplitude beat/warble from host-time jitter; locked edge synthesis strictly to `saturn_clock_ns`
- `V004-AUD-003` (`v0.0.4` / `FAT 5.1`) — Windows audio dead (single click only); rewrote persistent WinMM `waveOut` double-buffered SPSC worker
- `V004-AUD-004` (`v0.0.4` / `FAT 5.1`) — Windows audio played one octave low (stereo/mono stride mismatch); unified all 3 OS drivers on pure 1-ch mono & matched 4-WAV kit to real HP 48SX

### 6. Zero-Timer Clipboard Paste (`KEYSTATE`/`KEYBUFFER`) (6 Bugs)
- `V004-PASTE-001` (`v0.0.4` / `FAT 5.2`) — `Edit → Paste Numbers` injected nothing on `12345`; implemented hardware paste state machine
- `V004-PASTE-002` (`v0.0.4` / `FAT 5.2`) — `Paste Numbers` dropped trailing digit (`12345` → `1234`); fixed release/completion sequencing
- `V004-PASTE-003` (`v0.0.4` / `FAT 5.2`) — Timer/`INTOFF` `Paste String` failed on `ALPHA` double-tap & Key Click OFF (`-56 SF`); decompiled `gxrom-r`/`sxrom-j` and built zero-timer `KEYSTATE`/`KEYBUFFER` handshake (`x48_core_is_kbd_ready`, `tail`, `0x137` wakeup)
- `V004-PASTE-004` (`v0.0.4` / `FAT 5.2`) — Nested User RPL inserted stray newlines after `»`; added `just_closed_guil` & `paste_peek_guillemet()`
- `V004-PASTE-005` (`v0.0.4` / `FAT 5.2`) — Needed seamless paste in Real-Time & Accelerated across Unicode / Full ASCII / Kermit without keypress interruption; added auto-turbo/mute restore & full notation translation
- `V004-PASTE-006` (`v0.0.4` / `FAT 5.2`) — Stale shift/alpha RAM state caused inverted case on FreeBSD XFCE; hardened `start_paste()` with `x48_core_release_all_keys()`

### 7. Serial HAL, 3-OS Packaging, Windows Integration & Embedded Docs (7 Bugs)
- `UPSTREAM-002` (`v0.0.1` / `PRE-FAT 1.2`) — Implicit `grantpt`/`unlockpt`/`ptsname_r` in `src/serial.c` broke GCC 16 & FreeBSD; isolated in `hal/{Linux,BSD,Windows}/serial_*.c`
- `CORE-004` (`v0.0.3` / `FAT 0.2`) — Package conflict on `/usr/bin/checkrom` with classic `x48`; namespaced `xway48-{checkrom,dump2rom,mkcard}`
- `V004-BUILD-001` (`v0.0.3` / `FAT 0.2`) — Non-uniform OS builders & firewall gaps; unified all 3 OS builders under 6-Gate HAL Purity Firewall
- `WIN-004` (`v0.0.3` / `FAT 4.1`) — Missing Win32 taskbar/Start/About icon & NSIS `lzma`/`taskkill` AV triggers; added 7-res `.ico`, Per-Monitor V2 manifest, Cairo icon, `SetCompressor zlib`
- `V004-DOC-001` (`v0.0.4` / `FAT 4.5`) — 58 LCD PNGs missing in offline HTML User Guide; embedded all 58 PNGs + banner in `GResource` & extracted to cache
- `V004-WIN-001` (`v0.0.4` / `FAT 4.5`) — `Help → User Guide…` failed on Windows (`gspawn-win64-helper.exe`); added Zone 2 `x48_hal_open_uri()` (`PathCreateFromUrlW` + `ShellExecuteW`)
- `V004-DOC-002` (`v0.0.4` / `FAT 4.5`) — Offline banner matcher only checked `'alpha'` & Paste undocumented in Ch. 3 TOC; generalized matcher (`alpha`/`beta`/`release`) & updated `USER_GUIDE.md`

---

## 🐛 ERA 1 Defect & Remediation Log (`v0.0.1` – `v0.0.3` — All Verified `[ko->ok]` in `FAT 0.0.4`)

| ID | Milestone | FAT | File(s) | Severity | Status | Description & Engineering Remediation |
| :---: | :---: | :---: | :--- | :---: | :---: | :--- |
| `UPSTREAM-001` | `v0.0.1` | `0.1` | `src/romio.c:89` | Bug | `[ko->ok]` | Assignment `four[1] = 0x49` instead of `==` corrupted ROM detection. Fixed to `==`. |
| `UPSTREAM-002` | `v0.0.1` | `5.4` | `src/serial.c` | Blocker | `[ko->ok]` | Implicit `grantpt`/`unlockpt`/`ptsname_r` under GCC 16 & FreeBSD. Isolated into `hal/{Linux,BSD,Windows}/serial_*.c`. |
| `UPSTREAM-003` | `v0.0.1` | `0.1` | `src/{init,rpl,actions,register,debugger}.c` | Portability | `[ko->ok]` | GCC 16/Clang warnings, `#ifdef __FuntionProto__` typo, and POSIX `fcntl`/`read` in `debugger.c`. Fixed to ISO C11 (`fgets`). |
| `CORE-001` | `v0.0.1` | `2.5` | `src/{timer,actions}.c` | High | `[ko->ok]` | Historic 50× fast-clock bug caused by overwriting `set_t1`. Fixed `set_t1` invariant & 8192 Hz wall-clock lock (`0.0 s` drift). |
| `CORE-002` | `v0.0.1` | `1.3` | `src/init.c` | High | `[ko->ok]` | State version header collision broke classic `x48` saves. Decoupled `X48_STATE_VER = 0.6.4` from app `VERSION`. |
| `CORE-003` | `v0.0.1` | `0.1` | `src/memory.c` | Crash | `[ko->ok]` | NULL dereference on `saturn.port1`/`port2` during `--initialize` cold boot caused crash/zombie. Added NULL-guards across SX/GX. |
| `FE-KBD-001` | `v0.0.2` | `3.1` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | `F6` ignored and `Shift+=` (`+`) broken on international layouts. Designed Smart Hybrid Keyboard (pure PC `Shift`, `F1–F6`=`A–F`, `[`/`Ctrl-L`=LShift, `]`/`Ctrl-R`=RShift, `Alt`=Alpha). |
| `FE-SYM-001` | `v0.0.2` | `3.2` | `src/frontend/gtk3/FaceplateView.vala` | Medium | `[ko->ok]` | Cairo toy `show_text()` broke Unicode faceplate symbols. Migrated all legends to PangoCairo (`Pango.cairo_show_layout()`) with full Unicode fallback. |
| `FE-002` | `v0.0.2` | `4.3` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | Async `window.resize()` in `configure-event` caused self-shrinking window loop every second and diagonal drag jitter. Replaced with native `Gdk.Geometry` (`MIN_SIZE \| ASPECT`). |
| `FE-003` | `v0.0.2` | `4.3` | `src/frontend/gtk3/XWay48Frontend.vala` | Medium | `[ko->ok]` | Maximize/Restore forgot prior window position and size on Wayland. Fixed geometry state capture to ignore maximized frames. |
| `CORE-004` | `v0.0.3` | `0.2` | `builders/{linux,bsd}/` | Packaging | `[ko->ok]` | `.deb`/`.rpm`/`.pkg` conflict on `/usr/bin/checkrom` with classic `x48`. Namespaced packaged CLI tools to `xway48-{checkrom,dump2rom,mkcard}`. |
| `V003-PLL-001` | `v0.0.3` | `2.5` | `src/emulate.c` | High | `[ko->ok]` | Unthrottled active CPU made cursor blink and execution run far faster than hardware. Introduced sleep-controlled PI-DPLL (`200 Hz`, later upgraded to `500 Hz` in `v0.0.4`). |
| `FE-001` | `v0.0.3` | `4.2` | `src/frontend/gtk3/{XWay48Frontend.vala,x48_faceplate_data.c}` | High | `[ko->ok]` | GTK3 Wayland frameless mode ignored `set_decorated(false)` under KWin with `libgtk-nocsd.so.0`. Fixed via official `gdk_wayland_window_announce_csd/ssd()`. |
| `FE-MENU-001` | `v0.0.3` | `4.1` | `src/frontend/gtk3/XWay48Frontend.vala` | Medium | `[ko->ok]` | 3-dot popover menu did not integrate with KDE/GNOME Global Menu. Replaced with native `Gtk.Application` + `GLib.Menu` (`File \| Edit \| Help`). |
| `FE-COLOR-001` | `v0.0.3` | `3.2` | `src/frontend/gtk3/FaceplateView.vala` | Medium | `[ko->ok]` | Washed-out faceplate/key colors on Windows. Refined graphite chassis, 3D sculpted keycaps, and SX/GX legend contrast. |
| `WIN-001` | `v0.0.3` | `1.3` | `src/{romio,init,dump2rom,mkcard}.c` | Critical | `[ko->ok]` | Text-mode `fopen("r"/"w")` truncated binary ROM/RAM files on Win32 CRT + leaked `FILE *fp` locked `ram`. Switched to `"rb"/"wb"` + `fclose(fp)`. |
| `WIN-002` | `v0.0.3` | `1.1` | `hal/Windows/runtime_win32.c` | Critical | `[ko->ok]` | GLib `Process.spawn_sync` failed (`gspawn-win64-helper.exe` missing in Zero-DLL monolith) and `CreateProcessA`/`powershell.exe` triggered Norton AV. Replaced with in-process `WinHTTP` + `zlib`. |
| `WIN-003` | `v0.0.3` | `4.3` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | Combining `GDK_HINT_MAX_SIZE` + `GDK_HINT_ASPECT` collapsed Win32 Maximize to `240×483` in `WM_GETMINMAXINFO`. Removed `MAX_SIZE`. |
| `WIN-004` | `v0.0.3` | `4.1` | `hal/Windows/{xway48.rc,xway48.manifest}`, `BuildNsis.sh` | Medium | `[ko->ok]` | Missing Windows taskbar/Start/About icon and NSIS `lzma`/`taskkill` AV triggers. Added 7-res `xway48.ico`, Per-Monitor V2 manifest, Cairo `set_icon_list`, `SetCompressor zlib`, removed `taskkill /F`. |
| `V004-ROM-001` | `v0.0.3` | `1.1` | `src/frontend/gtk3/RomManager.vala` | Medium | `[ko->ok]` | Residual ROM discovery bypassed First-Run Setup Wizard. Isolated `<data_dir>/roms/` library + 2-option `hpcalc.org` / local import Wizard. |
| `V004-BUILD-001` | `v0.0.3` | `0.2` | `builders/{linux,bsd,windows}/` | High | `[ko->ok]` | Non-uniform OS builders with typos and incomplete HAL checks. Unified all 3 OS builders under strict 6-Gate HAL Purity Firewall. |

---

## 🐛 ERA 2 Defect & Remediation Log (`v0.0.4` / M4 — `19 [ko->ok]` + `1 [ko->imp]`)

| ID | Milestone | FAT | File(s) | Severity | Status | Description & Engineering Remediation |
| :---: | :---: | :---: | :--- | :---: | :---: | :--- |
| `V004-ROM-002` | `v0.0.4` | `1.2` | `src/init.c`, `src/core/core_input.c` | High | `[ko->ok]` | Switching `HP 48SX ↔ HP 48GX` overwrote shared flat RAM directory. Implemented FNV-1a hashed per-ROM `states/<sx\|gx>-<hash>/` slots + `Preferences` policies (`Save/Ask/Discard`). |
| `V004-LOCK-001` | `v0.0.4` | `1.6` | `hal/{Linux,BSD,Windows}/runtime_*.c` | High | `[ko->ok]` | Concurrent second launch risked corrupting active RAM files. Added kernel `flock` (POSIX) / `CreateMutexW` (Win32) single-instance lock + window focus raise. |
| `V004-TIME-001` | `v0.0.4` | `2.5` | `src/emulate.c`, `src/actions.c` | High | `[ko->ok]` | Disjoint Saturn/T2/Audio/PLL clocks caused drift, jitter, and SX/GX desync. Executed `MOC-0.0.4-TIME-001`: Single Synchronized `saturn_clock_ns` + **500 Hz (`T = 2 ms`) PI-DPLL** + deterministic `x48_period_seq` / `x48_pll_locked`. |
| `V004-TIME-002` | `v0.0.4` | `2.5` | `src/timer.{c,h}`, `hal/Windows/runtime_win32.c` | High | `[ko->ok]` | `timer.c` used 32-bit `long` on Win64 LLP64 risking T1/T2 overflow. Migrated to `uint64_t`/`int32_t` + high-res QPC-interpolated `x48_hal_wall_time()` on Windows. |
| `V004-TIME-003` | `v0.0.4` | `2.2` | `src/actions.c`, `src/core/lcd_core.c` | Medium | `[ko->ok]` | `ALPHA`/`BUSY` annunciators lagged behind `saturn.annunc` on `SHUTDN` entry. Flushed `ann_touched` + `lcd_core_present_if_dirty()` before `x48_fe_wait_event()`. |
| `V004-INPUT-001` | `v0.0.4` | `3.3` | `src/frontend/gtk3/XWay48Frontend.vala` | Medium | `[ko->ok]` | Held keys/shifts could stick across `Alt+Tab` or before clipboard paste. Added `x48_core_release_all_keys()` on `focus-out` and `start_paste()`. |
| `V004-DOC-001` | `v0.0.4` | `4.5` | `data/xway48.gresource.xml`, `UserGuide.vala` | Medium | `[ko->ok]` | 58 LCD PNG figures rendered in GitHub Markdown but failed to appear in embedded offline HTML User Guide. Embedded all 58 PNGs + banner in `GResource` and extracted dynamically into `<cache_dir>/`. |
| `V004-WIN-001` | `v0.0.4` | `4.5` | `hal/Interfaces/x48_runtime_hal.h`, `hal/*/runtime_*.c` | Critical | `[ko->ok]` | `Help → User Guide…` on Windows failed with *"Failed to execute helper program"* (`Gtk.show_uri_on_window()` looked for missing `gspawn-win64-helper.exe`). Replaced with Zone 2 `x48_hal_open_uri()` (`PathCreateFromUrlW` + `ShellExecuteW` on Win32; double-`fork` `xdg-open`/`gio open` on Unix). |
| `V004-DOC-002` | `v0.0.4` | `4.5` | `src/frontend/gtk3/UserGuide.vala`, `Documentation/USER_GUIDE.md` | Low | `[ko->ok]` | Offline banner matcher only checked `'alpha'` and Paste Numbers/String was missing from User Guide Ch. 3 TOC. Generalized offline matcher (`alpha`/`beta`/`release`) and documented Clipboard Paste in Ch. 3. |
| `V004-AUD-001` | `v0.0.4` | `5.1` | `hal/Linux/audio_linux.c`, `src/actions.c` | High | `[ko->ok]` | Beeper tones on Linux (PipeWire/PulseAudio) truncated too early on demo and backspace error. Added `x48_hal_audio_end_note()` flush on `SHUTDN`. |
| `V004-AUD-002` | `v0.0.4` | `5.1` | `hal/Linux/audio_linux.c`, `hal/BSD/audio_bsd.c` | High | `[ko->ok]` | Slow amplitude beat/warble on Linux audio from host-time jitter. Locked square-wave `OUT[2]` edge synthesis strictly to `saturn_clock_ns`. |
| `V004-AUD-003` | `v0.0.4` | `5.1` | `hal/Windows/audio_win32.c` | Critical | `[ko->ok]` | Windows audio completely dead (single "tick" only) on demo and backspace error. Rewrote WinMM backend with lock-free SPSC ring buffer and continuous double buffering. |
| `V004-AUD-004` | `v0.0.4` | `5.1` | `hal/{Linux,BSD,Windows}/audio_*.c`, `FAT/Test Files/Sounds/` | High | `[ko->ok]` | Windows audio played at exact half frequency (one octave low) due to stereo/mono frame stride mismatch. Unified all 3 OS drivers on pure mono (`1 ch`) and verified against 4-WAV reference kit & physical HP 48SX. |
| `V004-PASTE-001` | `v0.0.4` | `5.2` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | `Edit → Paste Numbers` injected nothing on `12345`. Implemented hardware paste queue state machine in `XWay48Frontend.vala`. |
| `V004-PASTE-002` | `v0.0.4` | `5.2` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | `Paste Numbers` dropped the trailing digit (`12345` → `1234`). Fixed release/completion sequencing in paste handshake. |
| `V004-PASTE-003` | `v0.0.4` | `5.2` | `src/memory.c`, `src/core/core_input.c`, `XWay48Frontend.vala` | Critical | `[ko->ok]` | Early timer-based and `INTOFF`-based `Paste String` failed on `ALPHA` double-tap and Key Click OFF (`-56 SF`). Decompiled `gxrom-r`/`sxrom-j` (`00768..008D4`, `009A5`, `00D9F`, `00655`); implemented 100% zero-timer `KEYSTATE`/`KEYBUFFER` handshake (`x48_core_is_kbd_ready()`, `x48_core_get_kbd_tail()`, `0x137` immediate wakeup). |
| `V004-PASTE-004` | `v0.0.4` | `5.2` | `src/frontend/gtk3/XWay48Frontend.vala` | High | `[ko->ok]` | Nested User RPL programs inserted stray newlines after `»`. Implemented `just_closed_guil` (`3× RIGHT` after text, `2× RIGHT` after inner `»`) and `paste_peek_guillemet()`. |
| `V004-PASTE-005` | `v0.0.4` | `5.2` | `src/frontend/gtk3/XWay48Frontend.vala`, `FAT/Test Files/Remote Programming/` | Medium | `[ko->ok]` | Needed seamless paste in both Real-Time and Accelerated modes across all 3 HP 48 notations without accidental keypress interruption. Added auto-turbo + auto-mute restore, full Unicode / Full ASCII (`<< >> ->`) / Kermit (`\<< \>> \->`) translation (preserving `"..."` strings), and uninterrupted normal paste. |
| `V004-PASTE-006` | `v0.0.4` | `5.2` | `src/frontend/gtk3/XWay48Frontend.vala` | Medium | `[ko->ok]` | First FreeBSD XFCE paste showed inverted letter case due to stale shift/alpha state in RAM (confirmed identical SHA-256 after Warm Reset). Hardened `start_paste()` with `x48_core_release_all_keys()`. |
| `V004-EE-001` | `v0.0.4` | `4.1` | `src/frontend/gtk3/{EasterEgg.vala,XWay48Frontend.vala}` | Polish | **`[ko->imp]`** | Legacy `Timeout.add` showcase desynced on Win32 SX and single-string rewrite loaded in ~30 s. Refactored to zero-timer act-by-act `DemoLine[]` on `KEYSTATE`/`KEYBUFFER` (`7 FREEZE`, Turbo plot + `PVIEW 2 WAIT`, verified instant click/key interrupt + RAM restore). **Remaining minor polish deferred to Beta 2 (`v0.2.0` -> Phase B.3 `[ko->test]` in `FAT 0.1.0`): smooth act pauses & plot flicker.** |

---

## 📁 Directory of Corresponding FAT Documents

1. [`FAT/2026-11-28 PRE-FAT 0.0.1.txt`](2026-11-28%20PRE-FAT%200.0.1.txt) — Covers `v0.0.1` (`M1` Core Isolation & First Live Wayland LCD): **CONCLUDED & FROZEN** (`8/8` = `100.0%`: `2 [ok]` + **`6 [ko->ok]`** across `6` unique defects `1:1`, `0 [ko]`).
2. [`FAT/2026-11-28 PRE-FAT 0.0.2.txt`](2026-11-28%20PRE-FAT%200.0.2.txt) — Covers `v0.0.2` (`M2` 49-Button SX/GX Vector Faceplate, PangoCairo, Smart Hybrid Keyboard & Aspect-Ratio Resize): **CONCLUDED & FROZEN** (`7/7` = `100.0%`: `3 [ok]` + **`4 [ko->ok]`** across `4` unique defects `1:1`, `0 [ko]`).
3. [`FAT/2026-11-28 FAT 0.0.3.txt`](2026-11-28%20FAT%200.0.3.txt) — Covers `v0.0.3` (`M3` 4-Contract C11 HAL, Modular Vala UI, Global Menu, ROM Wizard & 3-OS Builders): **CONCLUDED & FROZEN** (`161 [NA]`, deferred to `v0.0.4`; `11` unique M3 bring-up defects formally carried into live 7-platform verification in `FAT 0.0.4`).
4. [`FAT/2026-11-29 FAT 0.0.4.txt`](2026-11-29%20FAT%200.0.4.txt) — Covers `v0.0.4` (`M4` Finalization — End of Alpha Era, Unified 500 Hz Synchronized Clock, Pure-Mono 3-OS SPSC Audio, Zero-Timer `KEYSTATE`/`KEYBUFFER` Clipboard Paste & `DemoLine[]` Showcase, Per-ROM RAM Slots, Kernel Single-Instance Lock, 8-Language `GResource` i18n, 31-Chapter Offline-Illustrated User Guide): **CONCLUDED & FROZEN — `175/175 = 100.0%` 7-Platform Qualified** (`83 [ok]` + **`85 [ko->ok]`** across **`14` unique FAT test IDs** verifying all `30` unique `v0.0.3`+`v0.0.4` defects + **`7 [ko->imp]`** on `4.1` `V004-EE-001`, `0 [ko]`).
5. [`FAT/2026-11-29 FAT 0.1.0.txt`](2026-11-29%20FAT%200.1.0.txt) — Covers `v0.1.0` (**Public Beta 1 — Active**): Phase B transition cut from frozen `FAT 0.0.4` across all **7 platforms** (**`168 [ok]`** consolidated untouched per Phase B.1 [`83 + 85`] + **`7 [ko->test]`** Phase B.3 carry-over on `4.1` `V004-EE-001` deferred to Beta 2 / `v0.2.0`, `0 [  ]`, `0 [ko]`).
