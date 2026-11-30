# Windows

Windows-side configuration. Nix can't manage Windows, so this folder uses
plain files and `winget install`.

## Layout

```
windows/
├── bootstrap.ps1                 # Installs packages (winget) and copies configs into place
├── glazewm/config.yaml           # GlazeWM (i3-style tiling), mirrors linux/modules/window-managers/i3.nix
├── herdr-app/                    # Herdr desktop app settings, keys and theme
└── powershell/profile.ps1        # PowerShell profile
```

## Usage

From the repo root in PowerShell:

```powershell
.\windows\bootstrap.ps1
```

Use `-SkipPackages` to only copy the config files.

Existing files are backed up to `<name>.bak` before they are replaced. Files
that already match the repo are left alone.

## Notes

- Raycast is installed from the Microsoft Store, so it isn't in the winget file.
- Package IDs in `winget/configuration.winget` should be checked with
  `winget search` before the first run.
- After the config is copied, press `Alt+Shift+R` in GlazeWM to reload it.
