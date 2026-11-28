#
#  XWay48 — Windows FAT Environment & Fault-Tolerance Tester
#  Copyright (C) 2026 Sergio Melas <sergiomelas@gmail.com>
#
#  Usage: .\Test-Environments.ps1 <Corrupted|InvalidTypesAndRanges|EmptyProfile|FramelessProfile|restore>
#
param(
    [Parameter(Position=0)]
    [string]$Profile = ""
)

$CfgDir = Join-Path $env:LOCALAPPDATA "xway48"
$CfgFile = Join-Path $CfgDir "settings.ini"
$BackupFile = Join-Path $CfgDir "settings.ini.fat_backup"
$FreedesktopEnv = Join-Path $PSScriptRoot "..\..\Freedesktop\Environment"

if (-not $Profile) {
    Write-Host "Usage: .\Test-Environments.ps1 <Corrupted|InvalidTypesAndRanges|EmptyProfile|FramelessProfile|restore>" -ForegroundColor Cyan
    exit 1
}

New-Item -ItemType Directory -Force -Path $CfgDir | Out-Null

if ($Profile -eq "restore") {
    if (Test-Path $BackupFile) {
        Move-Item -Force $BackupFile $CfgFile
        Write-Host "[OK] Restored original settings.ini." -ForegroundColor Green
    } else {
        Write-Host "[INFO] No backup found." -ForegroundColor Yellow
    }
    exit 0
}

$SrcIni = Join-Path (Join-Path $FreedesktopEnv $Profile) "settings.ini"
if (-not (Test-Path $SrcIni)) {
    Write-Error "Profile '$Profile' not found at $SrcIni"
    exit 1
}

if ((Test-Path $CfgFile) -and (-not (Test-Path $BackupFile))) {
    Copy-Item $CfgFile $BackupFile
    Write-Host "[BACKUP] Saved original settings.ini -> $BackupFile" -ForegroundColor Yellow
}

Copy-Item -Force $SrcIni $CfgFile
Write-Host "[OK] Applied FAT profile '$Profile' to $CfgFile." -ForegroundColor Green
Write-Host "     Run xway48.exe, verify safe RAM defaults, then run: .\Test-Environments.ps1 restore"
