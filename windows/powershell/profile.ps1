# PowerShell profile, linked by windows/bootstrap.ps1.
# Keep it small: put machine-specific stuff in a separate file.

# Listing, matching the `ll` alias from the NixOS shell setup.
function ll { Get-ChildItem -Force @args }

# Git shortcuts
function gs { git status -sb @args }
function gl { git log --oneline --graph -n 20 @args }
