{
  config,
  pkgs,
  lib,
  inputs,
  username,
  userEmail,
  userFullName,
  ...
}:

{
  imports = [
    # Shared system modules this system wants
    ../../shared/system/nix.nix
    ../../shared/system/fonts.nix
    ../../shared/system/shell.nix
    ../../shared/system/stylix.nix
    ../../darwin/modules/programs/claude.nix
    ../../darwin/modules/programs/rancher.nix
    ../../darwin/modules/programs/1password.nix
    ../../darwin/modules/window-managers/aerospace.nix
  ];

  windowManagers.aerospace.enable = true;

  home-manager.backupFileExtension = "bak";

  home-manager.users.${username} = {
    imports = [
      # Shared Home Manager modules this system wants
      ../../shared/home-manager/core.nix
      ../../shared/home-manager/cli-tools.nix
      ../../shared/home-manager/development.nix
      ../../shared/home-manager/git.nix
      ../../shared/home-manager/zsh.nix
      ../../shared/home-manager/nixvim
      ../../shared/home-manager/terminals.nix
      ../../shared/home-manager/herdr-desktop
      ../../shared/home-manager/docker.nix
      ../../shared/home-manager/discord.nix
      ../../shared/home-manager/keymapp.nix
      ../../shared/home-manager/browser.nix
      ../../shared/home-manager/claude.nix
      ../../shared/home-manager/copilot.nix
      ../../darwin/modules/programs/karabiner.nix
      ../../darwin/modules/programs/raycast.nix
      ../../darwin/modules/programs/pinentry.nix
    ];

    # Personal projects track their work in GitHub issues, as on NixOS.
    herdrDesktop.tickets.tracker = "github";

    # macOS-specific tools and utilities
    home.packages = with pkgs; [ ];

    # Email configuration for this system
    accounts.email.accounts = {
      "Hotmail" = {
        primary = true;
        address = userEmail;
        userName = userEmail;
        realName = userFullName;
        thunderbird = {
          enable = true;
          settings = id: {
            "mail.server.server_${id}.authMethod" = 10;
            "mail.smtpserver.smtp_${id}.authMethod" = 10;
          };
        };
        imap = {
          authentication = "xoauth2";
          host = "outlook.office365.com";
          port = 993;
          tls.enable = true;
        };
        smtp = {
          authentication = "xoauth2";
          host = "smtp-mail.outlook.com";
          port = 587;
          tls = {
            enable = true;
            useStartTls = true;
          };
        };
      };
      "Gmail" = {
        primary = false;
        address = "lavigneer@gmail.com";
        userName = "lavigneer@gmail.com";
        realName = userFullName;
        thunderbird = {
          enable = true;
          settings = id: {
            "mail.server.server_${id}.authMethod" = 10;
            "mail.smtpserver.smtp_${id}.authMethod" = 10;
          };
        };
        imap = {
          authentication = "xoauth2";
          host = "imap.gmail.com";
          port = 993;
          tls.enable = true;
        };
        smtp = {
          authentication = "xoauth2";
          host = "smtp.gmail.com";
          port = 587;
          tls = {
            enable = true;
            useStartTls = true;
          };
        };
      };
    };
  };

  security.pam.services.sudo_local = {
    enable = true;
    reattach = true;
    touchIdAuth = true;
  };
  system.defaults = {
    dock = {
      tilesize = 18;
      largesize = 36;
      orientation = "bottom";
      static-only = true;
    };
  };

  # Let Determinate Nix manage things
  nix = {
    enable = lib.mkForce false;
    optimise.automatic = lib.mkForce false;
    gc.automatic = lib.mkForce false;
  };

}
