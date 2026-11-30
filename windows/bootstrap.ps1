# Applies the Windows side of the dotfiles repo on this machine.
#
# Usage (from the repo root, in PowerShell):
#   .\windows\bootstrap.ps1            # install packages and link configs
#   .\windows\bootstrap.ps1 -SkipPackages   # only link configs

param(
    [switch]$SkipPackages
)

$ErrorActionPreference = 'Stop'
$repoWindows = $PSScriptRoot

function Copy-WithBackup {
    param(
        [Parameter(Mandatory)] [string]$Source,
        [Parameter(Mandatory)] [string]$Destination
    )
    $destDir = Split-Path -Parent $Destination
    New-Item -ItemType Directory -Force -Path $destDir | Out-Null

    if (Test-Path $Destination) {
        $existing = Get-Item $Destination
        if ($existing.LinkType -eq 'SymbolicLink') {
            Remove-Item $Destination -Force
        }
        elseif (-not (Compare-Object (Get-Content $Source) (Get-Content $Destination))) {
            Write-Host "Unchanged: $Destination"
            return
        }
        else {
            $backup = "$Destination.bak"
            Move-Item $Destination $backup -Force
            Write-Host "Backed up existing file to $backup"
        }
    }

    Copy-Item $Source $Destination -Force
    Write-Host "Copied $Source -> $Destination"
}

if (-not $SkipPackages) {
    winget configure -f (Join-Path $repoWindows 'winget\configuration.winget') --accept-configuration-agreements
}

# GlazeWM reads its config from %USERPROFILE%\.glzr\glazewm\config.yaml
Copy-WithBackup `
    -Source (Join-Path $repoWindows 'glazewm\config.yaml') `
    -Destination (Join-Path $env:USERPROFILE '.glzr\glazewm\config.yaml')

# PowerShell 7 and Windows PowerShell 5.1 use different profile folders.
# Copy the same profile to both. Documents is often redirected (for example to
# OneDrive), so ask Windows for its real location instead of assuming %USERPROFILE%\Documents.
$profileSource = Join-Path $repoWindows 'powershell\profile.ps1'
$documents = [Environment]::GetFolderPath('MyDocuments')
if (Test-Path $profileSource) {
    Copy-WithBackup `
        -Source $profileSource `
        -Destination (Join-Path $documents 'PowerShell\Microsoft.PowerShell_profile.ps1')
    Copy-WithBackup `
        -Source $profileSource `
        -Destination (Join-Path $documents 'WindowsPowerShell\Microsoft.PowerShell_profile.ps1')
}

Write-Host 'Done. Press Alt+Shift+R in GlazeWM to reload its config.'
