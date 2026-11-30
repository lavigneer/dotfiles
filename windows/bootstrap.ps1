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

# Herdr desktop app (herdr-app). Its home is ~/.config/herdr-app on Windows too.
$herdrInstalled = (Get-Command herdr-app -ErrorAction SilentlyContinue) -or
    (Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\herdr-app\herdr-app.exe'))
if (-not $herdrInstalled) {
    Write-Host 'Herdr is not installed. Install it first, from PowerShell:'
    Write-Host '  irm https://releases.herdr.dev/app/install.ps1 | iex'
    Write-Host '(read the script first, per the Herdr docs). The config below is copied anyway.'
}

$herdrHome = Join-Path $env:USERPROFILE '.config\herdr-app'
$herdrSource = Join-Path $repoWindows 'herdr-app'
Copy-WithBackup `
    -Source (Join-Path $herdrSource 'keys.json') `
    -Destination (Join-Path $herdrHome 'keys.json')
Copy-WithBackup `
    -Source (Join-Path $herdrSource 'themes\kanagawa.json') `
    -Destination (Join-Path $herdrHome 'themes\kanagawa.json')

# settings.json is saved by the app itself, so merge the managed keys into it
# instead of replacing the file (same approach as the Nix module).
$settingsPath = Join-Path $herdrHome 'settings.json'
$managed = Get-Content (Join-Path $herdrSource 'settings.json') -Raw | ConvertFrom-Json
$current = if ((Test-Path $settingsPath) -and (Get-Item $settingsPath).Length -gt 0) {
    Get-Content $settingsPath -Raw | ConvertFrom-Json
} else {
    [pscustomobject]@{}
}
foreach ($prop in $managed.PSObject.Properties) {
    $current | Add-Member -NotePropertyName $prop.Name -NotePropertyValue $prop.Value -Force
}
New-Item -ItemType Directory -Force -Path $herdrHome | Out-Null
$current | ConvertTo-Json -Depth 10 | Set-Content -Path $settingsPath -Encoding utf8
Write-Host "Merged managed settings into $settingsPath"

Write-Host 'Done. Press Alt+Shift+R in GlazeWM to reload its config.'
