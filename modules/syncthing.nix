{
  config,
  lib,
  ...
}: let
  inherit
    (lib)
    mkConst
    mkIf
    ;

  port = 8384;
  listenAddress = "127.0.0.1";

  inherit (config.services.syncthing) enable;
in {
  options.chonkos.services.prometheus.exporters.syncthing = {
    enable = mkConst enable;
    listenAddress = mkConst listenAddress;
    port = mkConst port;
  };

  config = mkIf enable {
    systemd.services = {
      syncthing = {
        environment.STNODEFAULTFOLDER = "true";

        # Hardening
        serviceConfig = {
          ProtectClock = true;
          ProtectKernelTunables = true;
          ProtectKernelModules = true;
          ProtectKernelLogs = true;
          SystemCallFilter = "~@clock @cpu-emulation @debug @obsolete @module @mount @raw-io @reboot @swap";
          ProtectControlGroups = true;
          RestrictNamespaces = true;
          LockPersonality = true;
          MemoryDenyWriteExecute = true;
          RestrictRealtime = true;
          RestrictSUIDSGID = true;
        };
      };
    };

    services.syncthing = {
      user = config.chonkos.user;

      guiAddress = "${listenAddress}:${toString port}";

      overrideDevices = true;
      overrideFolders = true;

      settings = {
        gui = {
          theme = "dark";
        };

        options.urAccepted = -1; # Disable telemetry.
      };
    };
  };

  # TODO: I'd like the gui to listen on a unix domain socket to avoid using a
  # port,but syncthing-init breaks because of bad quoting and I cannot be
  # bothered to open the issue, and therefore I will leave a sample config here
  # so I can check back on this someday.

  # services.syncthing.guiAddress = "/run/syncthing/syncthing.sock";
  # # Ensure the runtime directory ("/run/syncthing") exists and
  # # has correct perms.
  # systemd.services.syncthing.serviceConfig = {
  #   StateDirectory = "syncthing";
  #   StateDirectoryMode = "0700";
  #   RuntimeDirectory = "syncthing";
  #   RuntimeDirectoryMode = "0750";
  # };
}
