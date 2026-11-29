#
#  XWay48 — Windows FAT Localization Switcher
#  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
#  Launches xway48.exe in any of the 9 embedded languages without changing
#  the Windows OS display language.
#
#  Usage: .\switch_lang.ps1 it   (or: en, it, es, fr, ca, de, uk, ru, zh_CN)
#
param(
    [Parameter(Position=0)]
    [string]$Lang = ""
)

$ValidLangs = @("en", "zh_CN", "it", "es", "fr", "ca", "de", "uk", "ru")
if (-not $Lang -or ($ValidLangs -notcontains $Lang)) {
    Write-Host "XWay48 Windows Localization Switcher" -ForegroundColor Cyan
    Write-Host "Usage: .\switch_lang.ps1 <lang>"
    Write-Host "Supported embedded languages: $($ValidLangs -join ', ')"
    exit 1
}

$Candidates = @(
    (Join-Path $PSScriptRoot "xway48.exe"),
    "C:\Program Files\XWay48\xway48.exe",
    "$env:LOCALAPPDATA\Programs\XWay48\xway48.exe",
    (Join-Path $PSScriptRoot "..\..\..\..\build\windows\xway48.exe")
)
$Exe = $Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Exe) {
    Write-Error "xway48.exe not found in Program Files, LOCALAPPDATA, or build\windows\"
    exit 1
}

Get-Process -Name xway48 -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 300

$env:LANGUAGE = $Lang
$env:LC_ALL = $Lang
$env:LANG = $Lang
Write-Host "Launching $Exe with LANGUAGE=$Lang ..." -ForegroundColor Green
Start-Process -FilePath $Exe
