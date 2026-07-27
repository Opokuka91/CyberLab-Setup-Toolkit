<#
===========================================================================
 Project : CyberLab Setup Toolkit
 Script  : Verify-CyberLab.ps1
 Author  : KAO Tech
 Version : 1.0.0
 Created : July 2026

 Purpose:
 Verifies that the CyberLab workstation is ready for cybersecurity lab work.

 Checks will include:
 - Folder structure
 - PowerShell
 - Git
 - Python
 - WinGet
 - VirtualBox
 - RAM
 - Storage
 - CPU virtualization

===========================================================================
#>

$ErrorActionPreference = 'Stop'

$ToolkitName = "CyberLab Verification Tool"
$Version = "1.0.0"

# Log configuration
$ToolkitRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogFolder = Join-Path -Path $ToolkitRoot -ChildPath "Logs"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$LogFile = Join-Path -Path $LogFolder -ChildPath "Verify-$Timestamp.log"

if (-not (Test-Path -Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null
}

Start-Transcript -Path $LogFile -Append

Write-Host "========================================="
Write-Host " $ToolkitName"
Write-Host " Version $Version"
Write-Host "========================================="
Write-Host ""

Write-Host "[INFO] Starting CyberLab verification..." -ForegroundColor Cyan
Write-Host ""

# CyberLab root folder
$CyberLabRoot = "C:\CyberLab"

# Required folder structure
$RequiredFolders = @(
    "Backups",
    "Documentation",
    "GitHub",
    "ISOs",
    "Logs",
    "Notes",
    "Portfolio",
    "Projects",
    "Screenshots",
    "Scripts",
    "Snapshots",
    "Templates",
    "Virtual Machines"
)

$PassedChecks = 0
$FailedChecks = 0

Write-Host "[INFO] Checking CyberLab folder structure..." -ForegroundColor Cyan
Write-Host ""

foreach ($FolderName in $RequiredFolders) {
    $FolderPath = Join-Path -Path $CyberLabRoot -ChildPath $FolderName

    if (Test-Path -Path $FolderPath) {
        Write-Host "[PASS] $FolderPath" -ForegroundColor Green
        $PassedChecks++
    }
    else {
        Write-Host "[FAIL] $FolderPath is missing" -ForegroundColor Red
        $FailedChecks++
    }
}


# Required command checks
$RequiredCommands = @(
    "pwsh",
    "git",
    "python",
    "winget",
    "code"
)

Write-Host "[INFO] Checking required commands..." -ForegroundColor Cyan
Write-Host ""

foreach ($Command in $RequiredCommands) {
    $CommandInfo = Get-Command $Command -ErrorAction SilentlyContinue

    if ($CommandInfo) {
        Write-Host "[PASS] $Command found at $($CommandInfo.Source)" -ForegroundColor Green
        $PassedChecks++
    }
    else {
        Write-Host "[FAIL] $Command was not found in PATH" -ForegroundColor Red
        $FailedChecks++
    }
}

# VirtualBox check
$VirtualBoxPath = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

Write-Host ""
Write-Host "[INFO] Checking VirtualBox..." -ForegroundColor Cyan
Write-Host ""

if (Test-Path -Path $VirtualBoxPath) {
    Write-Host "[PASS] VirtualBox found at $VirtualBoxPath" -ForegroundColor Green
    $PassedChecks++
}
else {
    Write-Host "[FAIL] VirtualBox was not found at $VirtualBoxPath" -ForegroundColor Red
    $FailedChecks++
}

Write-Host ""
Write-Host "Verification Summary"
Write-Host "Passed checks: $PassedChecks" -ForegroundColor Green
Write-Host "Failed checks: $FailedChecks" -ForegroundColor Red
Write-Host ""

Write-Host "Log saved to:"
Write-Host $LogFile

Stop-Transcript