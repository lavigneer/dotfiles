{ pkgs, ... }:

{
  # Keymapp - ZSA keyboard flashing and layout configuration
  home.packages = with pkgs; [
    keymapp
  ];
}
