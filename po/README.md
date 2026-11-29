# 🌍 XWay48 Monolithic Localization & Internationalization Guide

> **Project:** XWay48 (Native Wayland & Multi-OS HP 48SX / HP 48GX Saturn Calculator Emulator)  
> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026

XWay48 uses a **100% self-contained monolithic localization standard**. Unlike legacy applications that scatter external `.mo` files across `/usr/share/locale/<lang>/LC_MESSAGES/`, all compiled translation catalogs live **embedded in RAM via GLib `GResource`** inside the single `xway48` / `xway48.exe` executable.

---

## 🔒 Core Principle: Zero Host Pollution & Standalone Monolithic Binary

- **Zero external locale directories** in `.deb`, `.rpm`, FreeBSD `.pkg`, or Windows NSIS packages.
- Launching `xway48` or `xway48.exe` standalone on any supported desktop automatically translates the entire UI directly from internal memory with zero filesystem lookups.

---

## 1. 🗣️ Supported Languages (9 Languages — 100% Coverage)

| # | Language | Locale | Maintainer / Review Status | Coverage |
| :---: | :--- | :---: | :--- | :---: |
| 1 | **简体中文** (Simplified Chinese) | `zh_CN` | Initial catalog (native speaker review welcome) | **100% (`102/102`)** |
| 2 | **Italiano** (Italian) | `it` | Sergio Melas `<sergiomelas@gmail.com>` | **100% (`102/102`)** |
| 3 | **Español** (Spanish) | `es` | Sergio Melas `<sergiomelas@gmail.com>` | **100% (`102/102`)** |
| 4 | **Français** (French) | `fr` | Sergio Melas `<sergiomelas@gmail.com>` | **100% (`102/102`)** |
| 5 | **Català** (Catalan) | `ca` | Sergio Melas `<sergiomelas@gmail.com>` | **100% (`102/102`)** |
| 6 | **Deutsch** (German) | `de` | Initial catalog (native speaker review welcome) | **100% (`102/102`)** |
| 7 | **Українська** (Ukrainian) | `uk` | Initial catalog (native speaker review welcome) | **100% (`102/102`)** |
| 8 | **Русский** (Russian) | `ru` | [sfs](https://github.com/sfs-pra) (`@sfs-pra`) | **100% (`102/102`)** |
| 9 | **English** | `en` | Native in-source fallback language | **100% Native** |

---

## 2. 🗺️ Monolithic Architecture (Single Entry Point → 3 OS Builders)

### Step 1: Single Entry Point (`po/generate_translations.py`)
`po/generate_translations.py` is the **sole entry point** for defining, refining, or adding languages:
1. Extracts every `_("...")` string from `src/frontend/gtk3/*.vala` via `xgettext` into `po/xway48.pot`.
2. Generates every `po/<lang>.po` catalog and validates it with `msgfmt -c -v`.

### Step 2: Automatic Build-Time Discovery (`builders/{linux,bsd,windows}/`)
`BuildBin.sh` (Linux), `BuildBsd.sh` (FreeBSD), and `BuildWin.sh` (Windows) automatically:
1. Run `python3 po/generate_translations.py` (when `python3` is present).
2. Scan all `po/*.po`, compile each via `msgfmt` into temporary `locale/<lang>/xway48.mo` inside the build directory, and inject `<file compressed="true">locale/<lang>/xway48.mo</file>` into the build `GResource` XML alongside `USER_GUIDE.md`.
3. Pass `-DXWAY48_EMBEDDED_LANGS="<lang1>:<lang2>:..."` to the compiler.

**Adding a new language requires modifying ONLY `po/generate_translations.py`** — zero C code, zero XML, and zero build script changes are ever required.

### Step 3: Zero-Hardcode In-Memory Resolver (`src/frontend/gtk3/x48_i18n.{h,c}`)
- `x48_i18n_init()` reads `LANGUAGE`, `LC_ALL`, `LC_MESSAGES`, `LANG`, `setlocale(LC_MESSAGES, "")`, and `g_get_language_names()`, matching against `XWAY48_EMBEDDED_LANGS`.
- Loads `/io/github/sergiomelas/xway48/locale/<lang>/xway48.mo` directly from `GResource` in RAM.
- `x48_i18n_get(msgid)` performs a binary search on the `.mo` table in RAM (falling back immediately to native English if missing).

---

## 3. 🤝 Call for Translators

Want to refine an existing language or add a new one?
1. Edit the structured Python dictionary and `languages` list in [`po/generate_translations.py`](generate_translations.py).
2. Run `python3 po/generate_translations.py` to regenerate and validate all `.po` files (`msgfmt -c -v`).
3. Submit a Pull Request — the 3 OS builders will automatically embed your language into Linux, FreeBSD, and Windows binaries.
