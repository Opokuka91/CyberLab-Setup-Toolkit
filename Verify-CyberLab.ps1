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


# Hardware readiness checks
Write-Host ""
Write-Host "[INFO] Checking hardware readiness..." -ForegroundColor Cyan
Write-Host ""

$OperatingSystem = Get-CimInstance Win32_OperatingSystem
$ComputerSystem = Get-CimInstance Win32_ComputerSystem
$Processor = Get-CimInstance Win32_Processor | Select-Object -First 1
$SystemDrive = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$TotalRAMGB = [math]::Round($ComputerSystem.TotalPhysicalMemory / 1GB, 2)
$FreeSpaceGB = [math]::Round($SystemDrive.FreeSpace / 1GB, 2)
$TotalSpaceGB = [math]::Round($SystemDrive.Size / 1GB, 2)
$LogicalProcessors = $ComputerSystem.NumberOfLogicalProcessors

Write-Host "[INFO] OS: $($OperatingSystem.Caption) Build $($OperatingSystem.BuildNumber)" -ForegroundColor Cyan
Write-Host "[INFO] CPU: $($Processor.Name)" -ForegroundColor Cyan
Write-Host "[INFO] Logical processors: $LogicalProcessors" -ForegroundColor Cyan
Write-Host "[INFO] RAM: $TotalRAMGB GB" -ForegroundColor Cyan
Write-Host "[INFO] C: drive free space: $FreeSpaceGB GB of $TotalSpaceGB GB" -ForegroundColor Cyan
Write-Host ""

if ($TotalRAMGB -ge 32) {
    Write-Host "[PASS] RAM meets recommended CyberLab target: 32 GB or more" -ForegroundColor Green
    $PassedChecks++
}
elseif ($TotalRAMGB -ge 15) {
    Write-Host "[PASS] RAM meets practical minimum for a light CyberLab: 16 GB installed class" -ForegroundColor Yellow
    $PassedChecks++
}
else {
    Write-Host "[FAIL] RAM is below practical CyberLab minimum: 16 GB installed class" -ForegroundColor Red
    $FailedChecks++
}

if ($LogicalProcessors -ge 8) {
    Write-Host "[PASS] CPU logical processors meet recommended target: 8 or more" -ForegroundColor Green
    $PassedChecks++
}
elseif ($LogicalProcessors -ge 4) {
    Write-Host "[PASS] CPU logical processors meet minimum target: 4 or more" -ForegroundColor Yellow
    $PassedChecks++
}
else {
    Write-Host "[FAIL] CPU logical processors are below lab minimum: 4" -ForegroundColor Red
    $FailedChecks++
}

if ($Processor.VirtualizationFirmwareEnabled) {
    Write-Host "[PASS] CPU virtualization is enabled in firmware" -ForegroundColor Green
    $PassedChecks++
}
else {
    Write-Host "[FAIL] CPU virtualization is disabled in firmware" -ForegroundColor Red
    $FailedChecks++
}

if ($FreeSpaceGB -ge 250) {
    Write-Host "[PASS] C: drive free space meets recommended target: 250 GB or more" -ForegroundColor Green
    $PassedChecks++
}
elseif ($FreeSpaceGB -ge 100) {
    Write-Host "[PASS] C: drive free space meets minimum target: 100 GB or more" -ForegroundColor Yellow
    $PassedChecks++
}
else {
    Write-Host "[FAIL] C: drive free space is below lab minimum: 100 GB" -ForegroundColor Red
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