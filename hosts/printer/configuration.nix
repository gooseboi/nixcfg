{
  config,
  keys,
  modulesPath,
  ...
}: {
  imports = [
    "${modulesPath}/profiles/minimal.nix"
    "${modulesPath}/profiles/headless.nix"

    ./disk-config.nix
    ./hardware-configuration.nix
    ./printer.nix
  ];

  # Bootloader.
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
  };

  time.timeZone = "America/Montevideo";

  users.users.chonk = {
    isNormalUser = true;
    description = "chonk";
    extraGroups = ["wheel" "video" "audio" "dialout"];
    hashedPasswordFile = config.age.secrets.chonk-hashedPassword.path;
    openssh.authorizedKeys.keys = [
      keys.chonk
    ];
  };
  home-manager.users = {
    chonk.home.stateVersion = "24.11";
  };

  chonkos = {
    type = "server";
    user = "chonk";
    nix.useRemoteBuild = true;

    deploy.enable = true;

    git.enable = false;

    zsh.enableUserShell = true;
  };

  systemd.network = {
    enable = true;
    links = {
      "10-enig0" = {
        matchConfig.MACAddress = "24:1c:04:78:93:5c";
        linkConfig.Name = "enig0";
      };
    };
  };
  networking = {
    useNetworkd = true;
    useDHCP = true;
    interfaces.enig0.useDHCP = true;
    domain = "gooseman.net";
  };

  system.stateVersion = "25.05"; # This shouldn't be changed
}
