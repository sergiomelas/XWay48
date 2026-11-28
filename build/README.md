# XWay48 Prebuilt Multi-OS Deliverables (`build/`)

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **How These Are Built:** [`builders/README.md`](../builders/README.md)

---

## Directory Layout

```text
build/
├── linux/
│   ├── xway48                       # Standalone native Wayland Linux ELF binary (x86_64)
│   ├── dump2rom, mkcard, checkrom   # Standalone HP 48 ROM/card CLI utilities
│   ├── xway48_<ver>_amd64.deb       # Debian / Ubuntu / Mint package
│   └── xway48-<ver>-1.x86_64.rpm    # Fedora / openSUSE / RHEL package
├── bsd/
│   ├── xway48                       # Standalone native FreeBSD ELF binary (amd64)
│   ├── dump2rom, mkcard, checkrom   # Standalone HP 48 ROM/card CLI utilities
│   └── xway48-<ver>.pkg             # Native FreeBSD 15.x / GhostBSD pkg(8) archive
└── windows/
    ├── xway48.exe                   # Portable Zero-DLL Windows monolith (x64, Win 7 <-> 11+)
    └── XWay48-<ver>-Setup.exe       # 64-bit Windows Installer (NSIS, zlib)
```
