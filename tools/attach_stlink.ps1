# Windows host only: share the ST-Link with WSL2 / Docker Desktop so the dev
# container can flash, debug and open its virtual COM port.
#
# Needs usbipd-win once:  winget install usbipd
# Run in PowerShell BEFORE opening the dev container:
#     powershell -ExecutionPolicy Bypass -File tools\attach_stlink.ps1
# The first run asks for admin rights once ("usbipd bind").
# By default it stays running and re-attaches the probe after a replug;
# pass -Once to attach a single time and exit.
#
# While attached, the ST-Link is gone from Windows (no COMx, no
# STM32CubeProgrammer): close this window and replug to give it back.

param([switch]$Once)
$ErrorActionPreference = 'Stop'

if (-not (Get-Command usbipd -ErrorAction SilentlyContinue)) {
    throw "usbipd not found. Install it with: winget install usbipd"
}

# ST-Link V2, V2-1, V3 (VID:PID)
$stlinkIds = '0483:3748', '0483:374b', '0483:374e', '0483:374f',
             '0483:3752', '0483:3753', '0483:3754'

$line = usbipd list | Where-Object {
    $l = $_; $stlinkIds | Where-Object { $l -match "^\S+\s+$_" }
} | Select-Object -First 1
if (-not $line) { throw "No ST-Link found. Plug it in and check: usbipd list" }

$busid = ($line -split '\s+')[0]
Write-Host "ST-Link on bus id $busid"

if ($line -match 'Not shared') {
    Write-Host "Sharing it with WSL (admin prompt, needed once)..."
    Start-Process usbipd -Verb RunAs -Wait -ArgumentList 'bind', '--busid', $busid
}

if ($Once) {
    usbipd attach --wsl --busid $busid
    Write-Host "Attached. Now open the dev container."
} else {
    Write-Host "Attaching; keep this window open (re-attaches after replug). Ctrl-C to stop."
    usbipd attach --wsl --busid $busid --auto-attach
}
