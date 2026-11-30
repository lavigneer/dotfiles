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

# winget package IDs (check with `winget search --exact --id <id>` if one stops resolving).
# Raycast is not here: it was installed from the Microsoft Store.
$packages = @(
    @{ Id = 'Microsoft.WindowsTerminal'; Note = 'Windows Terminal (replacement for ghostty)' }
    @{ Id = 'Microsoft.PowerToys';       Note = 'PowerToys (window management helpers)' }
    @{ Id = 'glzr-io.glazewm';           Note = 'GlazeWM tiling window manager (i3-style)' }
    @{ Id = 'Git.Git';                   Note = 'Git, used by the dotfiles repo' }
)

if (-not $SkipPackages) {
    foreach ($pkg in $packages) {
        Write-Host "Installing $($pkg.Id): $($pkg.Note)"
        winget install --id $pkg.Id --exact --source winget --accept-package-agreements --accept-source-agreements --silent
        # winget exits non-zero when the package is already installed and up to date.
        # Only treat failures other than that as errors by checking the package list.
        if ($LASTEXITCODE -ne 0 -and -not (winget list --id $pkg.Id --exact --source winget 2>$null | Select-String -SimpleMatch $pkg.Id)) {
            throw "winget failed to install $($pkg.Id) (exit $LASTEXITCODE)"
        }
    }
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
if (-not $herdrInstalled -and -not $SkipPackages) {
    # Download the installer to a file first, so it can be read before it runs.
    $herdrScript = Join-Path ([IO.Path]::GetTempPath()) 'herdr-install.ps1'
    Invoke-WebRequest -Uri 'https://releases.herdr.dev/app/install.ps1' -OutFile $herdrScript -UseBasicParsing
    Write-Host "Running Herdr's installer (saved at $herdrScript)"
    & $herdrScript
} elseif (-not $herdrInstalled) {
    Write-Host 'Herdr is not installed. Re-run without -SkipPackages to install it.'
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
