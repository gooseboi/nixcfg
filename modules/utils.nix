{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit
    (lib)
    lists
    mkBoolOption
    mkDisableOption
    mkIf
    ;
  inherit (config.chonkos) isDesktop;

  cfg = config.chonkos.utils;

  ripgrep_config = "ripgrep/ripgreprc";
  wgetrc = "wgetrc";
in {
  options.chonkos.utils = {
    enable = mkDisableOption "enable utils";

    desktopInstall = mkBoolOption "install utils for desktop" isDesktop;
  };

  config = mkIf cfg.enable {
    chonkos.unfree.allowed =
      [
      ]
      ++ (lists.optionals cfg.desktopInstall [
        "discord"
        "discord-unwrapped"
        "drawio"
      ]);

    environment.systemPackages = with pkgs; let
      # Overrides to avoid duplication
      ffmpeg = ffmpeg-full;
      # This would normally use another ffmpeg. This is to avoid duplication.
      czkawka-full = pkgs.czkawka-full.override {extraPackages = [ffmpeg];};
      fastfetch =
        if cfg.desktopInstall
        then pkgs.fastfetch
        else pkgs.fastfetch-unwrapped;
      fortune = pkgs.fortune.override {withOffensive = true;};
    in
      [
        asciinema
        cowsay
        curl
        dig
        doggo
        dos2unix
        dust
        fastfetch
        fd
        file
        fortune
        fzf
        gdu
        htop
        iperf3
        jq
        just
        killall
        libxml2
        magic-wormhole
        man
        man-db
        man-pages
        man-pages-posix
        mc-monitor
        mcrcon
        moreutils
        p7zip
        ripgrep
        rsync
        simple-http-server
        socat
        speedtest-rs
        sqlite
        strace
        tealdeer
        time
        traceroute
        tree
        unrar-free
        unzip
        vimv-rs
        watch
        wget
        xxd
        zip
        zstd

        # Hardware
        dmidecode
        ethtool
        powertop
        smartmontools
        usbutils
        util-linux
      ]
      ++ lists.optionals (config.nixpkgs.hostPlatform.system == "x86_64-linux") [
        # Hardware
        cpufrequtils
      ]
      ++ lists.optionals cfg.desktopInstall [
        anki
        appimage-run
        blender
        (calibre.override {speechSupport = false;}) # For ebook-convert
        compose2nix
        czkawka-full
        discord
        drawio
        ferdium
        ffmpeg
        gimp
        gparted
        graphviz
        handbrake
        helium
        hyperfine
        imagemagickBig
        libnotify
        libqalculate
        libreoffice-stable
        librsvg
        localsend
        losslesscut-bin
        mcman
        # nbt-explorer
        nix-update
        obs-studio
        oha
        onlyoffice-desktopeditors
        openscad
        opustags
        packwiz
        pandoc
        pavucontrol
        playerctl
        prettier
        python3.pkgs.grip
        restic
        rust-stakeholder
        scrcpy
        seahorse
        thunar
        thunderbird
        typos
        ungoogled-chromium
        what-anime-cli
        wl-clipboard
        xdg-ninja
        yt-dlp
        zapfast
        zen-browser

        # Hardware
        btrfs-progs
        dosfstools
        exfatprogs
        ntfs3g
        zfs
      ];

    programs.fuse = mkIf cfg.desktopInstall {
      enable = true;
      userAllowOther = true;
    };

    # Alias fusermount to fusermount3, for programs that require the legacy
    # binary.
    security.wrappers = mkIf cfg.desktopInstall {
      fusermount = {
        group = "root";
        owner = "root";
        setuid = true;
        source = "${lib.getBin pkgs.fuse3}/bin/fusermount3";
      };
    };

    environment.shellAliases = mkIf cfg.desktopInstall {
      opusedit = "opustags --edit --in-place";
    };

    home-manager.sharedModules = [
      (homeInputs: let
        homeConfig = homeInputs.config;
      in {
        programs.btop = {
          enable = true;
          settings = {
            vim_keys = true;
          };
        };

        # programs.fzf.enable = true;

        home.sessionVariables = {
          RIPGREP_CONFIG_PATH = "${homeConfig.xdg.configHome}/" + ripgrep_config;
          WGETRC = "${homeConfig.xdg.configHome}/" + wgetrc;
        };

        xdg.configFile = {
          ${ripgrep_config}.text = "";
          ${wgetrc}.text = ''
            hsts-file = ${homeConfig.xdg.cacheHome}/wget-hsts
          '';
        };
      })
    ];
  };
}
