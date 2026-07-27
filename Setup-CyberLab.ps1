<#
===========================================================================
 Project : CyberLab Setup Toolkit
 Script  : Setup-CyberLab.ps1
 Author  : KAO Tech
 Version : 1.0.0
 Created : July 2026

 Purpose:
 Installs and prepares the CyberLab workstation.

 This script is safe to run multiple times.
 It only creates missing folders and installs missing software.

===========================================================================

#>

# Stop on unexpected errors
$ErrorActionPreference = 'Stop'

# Toolkit information
$ToolkitName = "CyberLab Setup Toolkit"
$Version = "1.0.0"

# Log configuration
$ToolkitRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$LogFolder = Join-Path -Path $ToolkitRoot -ChildPath "Logs"
$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$LogFile = Join-Path -Path $LogFolder -ChildPath "Setup-$Timestamp.log"

# Create the Logs folder if it doesn't exist
if (-not (Test-Path -Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory -Force | Out-Null
}

# Start logging everything shown in the terminal
Start-Transcript -Path $LogFile -Append
Write-Host "========================================="
Write-Host " $ToolkitName"
Write-Host " Version $Version"
Write-Host "========================================="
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

Write-Host "Checking CyberLab folder structure..."
Write-Host ""

foreach ($FolderName in $RequiredFolders) {

    $FolderPath = Join-Path -Path $CyberLabRoot -ChildPath $FolderName

    if (Test-Path -Path $FolderPath) {
        Write-Host "[EXISTS]  $FolderPath"
    }
    else {
        New-Item -Path $FolderPath -ItemType Directory -Force | Out-Null
        Write-Host "[CREATED] $FolderPath"
    }
}

Write-Host ""
Write-Host "Folder verification completed."

Write-Host ""
Write-Host "Log saved to:"
Write-Host $LogFile

Stop-Transcript