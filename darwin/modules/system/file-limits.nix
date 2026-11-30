{
  config,
  pkgs,
  lib,
  ...
}:

let
  maxfiles = 524288;
  maxfilesperproc = 65536;
in

{
  # Raise file descriptor limits on macOS. macOS defaults are low
  # (256 soft / 10240 hard per process), which breaks tools that open many
  # files at once (watchers, builds, language servers).
  #
  # macOS has no persistent sysctl.conf, so this runs at boot as a
  # LaunchDaemon: it raises the kernel-wide limit (kern.maxfiles), the
  # per-process ceiling (kern.maxfilesperproc), and launchd's own limits
  # (launchctl limit maxfiles), which every new session then inherits.
  launchd.daemons.raise-file-limits = {
    script = ''
      /usr/sbin/sysctl -w kern.maxfiles=${toString maxfiles}
      /usr/sbin/sysctl -w kern.maxfilesperproc=${toString maxfilesperproc}
      /bin/launchctl limit maxfiles ${toString maxfilesperproc} ${toString maxfiles}
    '';
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = false;
    };
  };
}
