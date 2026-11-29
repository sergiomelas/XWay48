# XWay48 V0.1.0 (Public Beta 1 — End of Alpha Era & 100% 7-Platform FAT Qualified Multi-OS Beta) Detailed Technical Changelog

> [!NOTE]
> **🚀 ISA-88 QUALIFICATION STATUS: `v0.1.0` (PUBLIC BETA 1 — `168 [ok]` CONSOLIDATED + `7 [ko->test]` PHASE B.3 CARRY-OVER ON `4.1` DEFERRED TO BETA 2)**  
> Following the `100.0%` live multi-OS qualification of `v0.0.4` ([`FAT/2026-11-29 FAT 0.0.4.txt`](../FAT/2026-11-29%20FAT%200.0.4.txt): **`83 [ok] | 85 [ko->ok]` across `14` unique FAT test IDs | `7 [ko->imp]` (`4.1` `V004-EE-001`) | `0 [ko]` • `40` lifetime unique bugs squashed**) across Linux Wayland (`KWin`), FreeBSD (`GNOME`/`XFCE`), and Windows `7 ⟷ 11+`, XWay48 graduates from the Alpha Engineering Era (`M0–M4`) to **Public Beta 1 (`v0.1.0`)**.  
> Active 7-Platform Beta 1 FAT Baseline: [`FAT/2026-11-29 FAT 0.1.0.txt`](../FAT/2026-11-29%20FAT%200.1.0.txt) (**`168 [ok]`** Phase B.1 consolidation + **`7 [ko->test]`** Phase B.3 carry-over from `4.1` `[ko->imp]` [act pauses & plot flicker polish deferred to Beta 2 / `v0.2.0`], `0 [  ]`, `0 [ko]` — awaiting community bug reports through December 2026).

Release Series: **V0.1.x Series (Public Beta Era — Beta 1 ➔ Beta 2 ➔ `v1.0.0` Stable)**  
Current Milestone: **V0.1.0 (`Public Beta 1`)**  
Status: **ACTIVE PUBLIC BETA 1 (`168 [ok] | 7 [ko->test]` deferred Beta 2 | `0 [ko]`) & BUILT ACROSS LINUX (`.deb`/`.rpm`), FREEBSD 15.1 (`.pkg`) & WINDOWS (`xway48.exe` / `Setup.exe`)**  
Maintainer: **Sergio Melas** (sergiomelas@gmail.com, GitHub: [@sergiomelas](https://github.com/sergiomelas))  
Architecture References:
- [`Documentation/Architecture/README.md`](../Documentation/Architecture/README.md) (`DOC-ARCH-MASTER-001`)
- [`Documentation/Architecture/SATURN_CORE_ENGINE.md`](../Documentation/Architecture/SATURN_CORE_ENGINE.md) (`DOC-ARCH-CORE-002`)
- [`Documentation/Architecture/HAL_FRONTEND_GTK3.md`](../Documentation/Architecture/HAL_FRONTEND_GTK3.md) (`DOC-ARCH-FE-003`)
- [`Documentation/Architecture/HAL_AUDIO_AND_IO.md`](../Documentation/Architecture/HAL_AUDIO_AND_IO.md) (`DOC-ARCH-IO-004`)
- [`Documentation/Architecture/HAL_LINUX_BACKEND.md`](../Documentation/Architecture/HAL_LINUX_BACKEND.md) (`DOC-ARCH-LIN-005`)
- [`Documentation/Architecture/HAL_BSD_BACKEND.md`](../Documentation/Architecture/HAL_BSD_BACKEND.md) (`DOC-ARCH-BSD-006`)
- [`Documentation/Architecture/HAL_WINDOWS_BACKEND.md`](../Documentation/Architecture/HAL_WINDOWS_BACKEND.md) (`DOC-ARCH-WIN-007`)

---

## 1. 🚀 Graduation from Alpha (`v0.0.4`) to Public Beta 1 (`v0.1.0`)

- **Why:**
  - All 5 foundational Alpha milestones (`M0` Architecture Freeze through `M4` 3-OS Finalization) are complete and live-verified across Linux Wayland, FreeBSD, and Windows (`175/175 [ok]`, `0 [ko]`, `13/13` ERA 1 defects `[ko->ok]`, all 6 HAL Purity Firewall Gates GREEN).
- **What Changed in `v0.1.0` (Beta 1):**
  - **Single Source of Truth Bump (`VERSION`):** Promoted `Version=0.1.0`, `Decoration=Beta 1`, propagating automatically across Meson (`config.h`), Windows PE manifest/version info (`xway48.manifest`, `xway48.rc`), `AboutDialog`, `EasterEgg`, and all 4 canonical OS packagers.
  - **9-Language Monolithic Localization (+ Russian `ru` by `[@sfs-pra](https://github.com/sfs-pra)`):** Integrated complete Russian (**Русский**, `ru`, `102/102` strings) translation contributed by `sfs` (`@sfs-pra`) into `po/generate_translations.py`, `po/ru.po`, `VERSION` (`About → Credits` & `EasterEgg`), `po/README.md`, `README.md`, `CONTRIBUTING.md`, `Documentation/USER_GUIDE.md`, and the Linux/FreeBSD/Windows localization switchers (`en`, `it`, `es`, `fr`, `ca`, `de`, `uk`, `ru`, `zh_CN`).
  - **Online Issue Reporting & Zero-LaTeX Offline User Guide (`AboutDialog.vala`, `XWay48Frontend.vala`, `UserGuide.vala`, `Documentation/USER_GUIDE.md`):** Added `Help → Report a _Bug Online...` reading `[Release] IssuesUrl` from `VERSION` via Zone 2 `x48_hal_open_uri()`, added `<option value="ru">Русский</option>` to the embedded guide language switcher, and converted all `133` raw LaTeX expressions (`87` in `USER_GUIDE.md`) to pure Unicode plus `7` Mermaid `<...>` placeholders to `{...}` for clean offline rendering.
  - **Beta 1 Release Artwork & Future-Proof Offline Guide Banner (`Beta Release Pic - *.png`, `data/alpha_banner.jpg`, `UserGuide.vala`):** Archived `v0.0.4` banners under `Banners/V0.0.4/`, generated official `0.1.0 BETA 1` GitHub & Social banners (`500 Hz PI-DPLL`, `100% FAT 7-OS`), updated `UserGuide.vala` offline banner matching to accept `alpha`/`beta`/`release`, and highlighted `Clipboard Paste` directly in `Documentation/USER_GUIDE.md` Chapter 3 Table of Contents.
  - **Public Roadmap & Translator Call (`README.md`):** Added the formal **Project Roadmap & Milestones** (`Public Beta 1` through December 2026 ➔ `Public Beta 2` in March 2027 ➔ `v1.0.0` Stable Release) alongside the **Call for Translators** (`po/generate_translations.py`).
  - **4-Way Atomic FAT Phase B Cut (`FAT/2026-11-29 FAT 0.1.0.txt`):** Consolidated `83 [ok] + 85 [ko->ok]` into `168 [ok]` (Phase B.1) and carried `4.1` `[ko->imp]` (`V004-EE-001` — act pauses & plot flicker polish deferred to Beta 2) forward as `7 [ko->test]` (Phase B.3), keeping all lines `<= 88` cols, while freezing `FAT/2026-11-29 FAT 0.0.4.txt` alongside `PRE-FAT 0.0.1` (`6` unique bugs), `PRE-FAT 0.0.2` (`4` unique bugs), and `XWAY48_LIFETIME_BUG_REGISTER.md` (`41` unique bugs: `40 [ko->ok]` + `1 [ko->imp]`).
  - **3-OS `v0.1.0` Deliverables Built Sequentially:**
    - **Linux (`build/linux/`):** `xway48`, `xway48_0.1.0_amd64.deb`, `xway48-0.1.0-1.x86_64.rpm` — **Gates 1–5 GREEN**, `0` `libX11`/`libXext`.
    - **Windows (`build/windows/`):** `xway48.exe` (Zero-DLL PE32+), `XWay48-0.1.0-Setup.exe` — **Gates 1–4 & Gate 6 Zero-DLL GREEN**.
    - **FreeBSD 15.1 (`build/bsd/`):** `xway48`, `xway48-0.1.0.pkg` — **Gates 1–5 GREEN**, `0` `/proc`/`/sys`.
- **Result:**
  - Clean, self-contained **Public Beta 1 (`v0.1.0`)** ready for community testing and bug-report collection through December 2026.
