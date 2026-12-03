{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Orca (orca.dev) - agent worktree manager: terminals, repos, embedded browser.
  # Third-party tap; Homebrew 6.0+ requires tap trust for activation. The
  # tap-qualified token is required: homebrew/cask has a disabled `orca` cask
  # (failed Gatekeeper check, 2026-09-01) that shadows the tap without it.
  homebrew.taps = [
    {
      name = "stablyai/orca";
      trusted = true;
    }
  ];
  homebrew.casks = [ "stablyai/orca/orca" ];
}
