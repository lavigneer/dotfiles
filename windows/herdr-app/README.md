# Herdr desktop app (Windows)

Windows counterpart of `shared/home-manager/herdr-desktop/default.nix`. Herdr's
home on Windows is `%USERPROFILE%\.config\herdr-app`, the same path as on Linux and macOS.

## Files

- `settings.json`: the keys Nix owns (font, font size, Kanagawa theme, dark appearance, telemetry off). `bootstrap.ps1` merges these into the live file and keeps whatever else the app saved.
- `keys.json`: Herdr's default keys, plus the Ctrl+B tmux-style bindings from the Nix module and sheltie's Work and Review sidebar keys.
- `themes/kanagawa.json`: Kanagawa base16 palette, mapped the same way as the Nix module.

## Not carried over

- **sheltie mods and layouts** (projects, tickets, work sidebar). The Nix module builds them from the sheltie flake, with tool paths from the Nix store. On Windows they need their own install and paths, so they're left out for now.
- **`herdr-core` CLI settings.** Installed by Herdr's own installer.

## Install

Install the app with Herdr's installer (read it first, as the Herdr docs say). `bootstrap.ps1` will print the command if it doesn't find the app.
