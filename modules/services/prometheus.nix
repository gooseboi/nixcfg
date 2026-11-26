{
  config,
  lib,
  ...
}: let
  inherit
    (lib)
    filterAttrs
    mapAttrsToList
    mkEnableOption
    mkMerge
    mkIf
    removePrefix
    ;

  port = 9090;
  dataDir = "/var/lib/prometheus";

  cfg = config.chonkos.services.prometheus;
in {
  options.chonkos.services.prometheus = {
    nodeExporter = mkEnableOption "enable prometheus node exporter";
    collector = mkEnableOption "enable prometheus collector";
  };

  config = mkMerge [
    {
      services.prometheus = mkIf cfg.nodeExporter {
        exporters.node = {
          enable = true;
          enabledCollectors = [
            "btrfs"
            "cpu"
            "cpufreq"
            "diskstats"
            "ethtool"
            "filesystem"
            "hwmon"
            "meminfo"
            "netdev"
            "nvme"
            "powersupplyclass"
            "processes"
            "systemd"
            "tcpstat"
            "thermal_zone"
          ];
        };
      };
    }
    {
      services.prometheus = {
        enable = cfg.collector;

        listenAddress = "127.0.0.1";
        inherit port;

        stateDir = removePrefix "/var/lib/" dataDir;

        retentionTime = "5w";
        globalConfig.scrape_interval = "10s";

        scrapeConfigs =
          (config.services.prometheus.exporters
            // config.chonkos.services.prometheus.exporters)
          |> filterAttrs (exporterName: exporterConfig:
            !(builtins.elem exporterName [
              # Removed modules
              "minio"
              "rspamd"
              "tor"
              "unifi-poller"

              # Don't have config
              "assertions"
              "warnings"
            ]))
          |> filterAttrs (exporterName: exporterConfig: exporterConfig.enable)
          |> mapAttrsToList (exporterName: exporterConfig: {
            job_name = exporterName;

            static_configs = [
              {
                targets = ["127.0.0.1:${toString exporterConfig.port}"];
              }
            ];
          });
      };
    }
  ];
}
