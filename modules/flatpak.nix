{
  config,
  lib,
  ...
}: let
  inherit
    (lib)
    mkBoolOption
    mkIf
    ;

  inherit (config.chonkos) isDesktop;

  cfg = config.chonkos.flatpak;
in {
  options.chonkos.flatpak = {
    enable = mkBoolOption "enable flatpak install" isDesktop;
  };

  config = mkIf cfg.enable {
    services.flatpak.enable = true;
  };
}
