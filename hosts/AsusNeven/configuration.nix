{ config, pkgs, lib, inputs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Demarrage securise avec acces au menu de secours
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 3; # 3 secondes pour permettre de choisir une generation precedente en cas de souci

  # Reseau et nom de la machine (sans underscore pour respecter la RFC 1123 DNS)
  networking.hostName = "AsusNeven";
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false; # Desactive l'economie d'energie Wi-Fi pour une reception et portee maximales
  };

  # Cache DNS local ultra-rapide (reponses en 0 ms apres la 1ere requete au lieu de 2 secondes)
  services.resolved = {
    enable = true;
    settings.Resolve.DNSSEC = "allow-downgrade";
  };

  # Pare-feu actif
  networking.firewall.enable = true;

  environment.pathsToLink = [ "/share/applications" "/share/xdg-desktop-portal" ];

  # Localisation et claviers
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";

  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };
  console.keyMap = "fr";

  services.syncthing = {
    enable = true;
    user = "harpocrate";
    dataDir = "/home/harpocrate";
    configDir = "/home/harpocrate/.config/syncthing";
    guiAddress = "127.0.0.1:8384";
  };

  programs.obs-studio.enable = true;

  services.udisks2.enable = true;

  # Support du transfert de fichiers smartphone par câble (Android MTP & iPhone/iPad iOS)
  services.gvfs.enable = true;    # Active GVfs (MTP/AFC, partages réseau et corbeille amovible pour Dux Files)
  services.usbmuxd.enable = true; # Démon USB pour appareils Apple (iOS)

  services.fprintd.enable = true;

  hardware.bluetooth.enable = true; # Active le support BlueZ
  hardware.bluetooth.powerOnBoot = true; # Allume le Bluetooth au démarrage

  virtualisation.docker.enable = true;

  # Variables d'environnement globales du système
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    LIBVA_DRIVER_NAME = "iHD";
  };

  # Acceleration Materiel
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libva-utils
      intel-vaapi-driver
      intel-compute-runtime # Support OpenCL indispensable pour DaVinci Resolve
    ];
  };

  # Activation du bus I2C pour communiquer avec le NumberPad et module TCP BBR
  hardware.i2c.enable = true;
  boot.kernelModules = [ "i2c-dev" "tcp_bbr" ];

  # Optimisation reseau TCP BBR (Google) : debit maximal et ping stable sur Wi-Fi
  boot.kernel.sysctl = {
    "net.core.default_qdisc" = "fq";
    "net.ipv4.tcp_congestion_control" = "bbr";
  };

  nixpkgs.config = {
    allowUnfree = true;
  };

  services.asus-numberpad-driver = {
    enable = true;
    layout = "up5401ea";
    wayland = true;
    waylandDisplay = "wayland-1";

    config = {
      "activation_time" = "0.1";
      "top_left_icon_activation_time" = "0.25";
      "top_left_icon_brightness_func_max_min_only" = "0";
      "enabled_touchpad_pointer" = "0";
      "sys_numlock_enables_numpad" = "0";
    };
  };

  services.thermald.enable = true;
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;

  # Preservation de la batterie Asus (limite la charge a 80% sur secteur pour prolonger sa duree de vie)
  systemd.tmpfiles.rules = [
    "w /sys/class/power_supply/BAT0/charge_control_end_threshold - - - - 80"
  ];

  # Audio pipewire
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  hardware.enableAllFirmware = true;
  # Renommé en services.pulseaudio dans les versions récentes de nixpkgs
  services.pulseaudio.enable = false;

  # Environnement graphique Niri + DMS (Dux Modular Shell) + Qylock
  programs.niri.enable = true;
  programs.dank-material-shell = {
    enable = true;
    systemd = {
      enable = true;
      restartIfChanged = true;
    };
    # Options intégrées
    enableSystemMonitoring = true; # dgop
    enableDynamicTheming   = true; # matugen (thème basé sur le fond d'écran)
    enableAudioWavelength  = true; # visualiseur audio cava
    enableCalendarEvents   = true; # khal
  };

  # Gestionnaire de fichiers natif de l'écosystème DMS (désormais inclus dans nixpkgs)
  programs.dux-files = {
    enable = true;
    systemd = {
      enable = true;
      restartIfChanged = true;
    };
    portal.enable = true;
  };
  xdg.portal.config.niri."org.freedesktop.impl.portal.FileChooser" = [ "dfiles" ];

  # ==========================================
  # CONNEXION AUTOMATIQUE DIRECTE (SANS REGREET)
  # ==========================================
  services.greetd = {
    enable = true;
    settings = {
      initial_session = {
        command = "${pkgs.niri}/bin/niri-session";
        user = "harpocrate";
      };
      default_session = {
        command = "${pkgs.niri}/bin/niri-session";
        user = "harpocrate";
      };
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions = {
      enable = true;
      highlightStyle = "fg=8";
    };
    syntaxHighlighting = {
      enable = true;
      styles = {
        command = "fg=2";
        # error = "fg=1";
      };
    };
  };

  programs.starship = {
    enable = true;
    presets = [ "pure-preset" ];
    settings = {
      add_newline = false;
      # Tu pourras customiser le style ici plus tard si tu veux
    };
  };

  # Swap compresse en RAM (evite les freezes et prolonge la duree de vie du SSD)
  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  users.users.harpocrate = {
    isNormalUser = true;
    description = "Harpocrate";
    extraGroups = [ "docker" "networkmanager" "wheel" "video" "input" ];
    shell = pkgs.zsh;
    # Les paquets utilisateurs (firefox, kitty, git, etc.) sont geres via Home-Manager
  };

  # ==========================================
  # POLICES DE CARACTÈRES (NERD FONTS & EMOJIS)
  # ==========================================
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-code
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      font-awesome
    ];
    fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" "Noto Color Emoji" ];
      sansSerif = [ "Inter" "Noto Sans" ];
      serif = [ "Noto Serif" ];
      emoji = [ "Noto Color Emoji" ];
    };
  };

  services.gnome.gnome-keyring.enable = true;

  # Déverrouillage par empreinte digitale (touchpad) et trousseau de clés
  security.pam.services.greetd = {
    enableGnomeKeyring = true;
    fprintAuth = true;
  };

  # Support pour exécuter les binaires dynamiques précompilés sur NixOS
  programs.nix-ld.enable = true;
  
  environment.systemPackages = with pkgs; [
    vim
    wget
    curl
    xwayland-satellite

    # Outils smartphone / transfert de fichiers par câble
    android-tools          # Commandes adb et fastboot pour Android
    libmtp                 # Outils et bibliothèque MTP pour Android
    android-file-transfer  # Application graphique dédiée au transfert Android (MTP)
    libimobiledevice       # Outils pour appareils Apple (iPhone / iPad)
    ifuse                  # Montage FUSE pour appareils Apple

    # TUIOS depuis le flake du projet (0.10.x)
    inputs.tuios.packages.${pkgs.stdenv.hostPlatform.system}.tuios
  ];

  # Configuration du demarrage silencieux (Masque les logs [OK])
  boot.consoleLogLevel = 0;

  boot.kernelParams = [
    "quiet"
    "splash"
    "rd.systemd.show_status=false"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
    "loglevel=3"
  ];

  boot.extraModprobeConfig = ''
    options snd-hda-intel model=headset-mic

    # Optimisations Wi-Fi Intel AX211 (Pleine puissance radio et anti-deconnexions)
    options iwlwifi uapsd_disable=1
    options iwlmvm power_scheme=1
  '';

  programs.kdeconnect.enable = true;

  # Interface graphique de demarrage
  boot.plymouth.enable = true;
  # boot.plymouth.theme = "bgrt"; # Optionnel : décommente si tu veux le thème du constructeur au lieu du flocon NixOS

  # Optimisation du Nix Store et nettoyage automatique hebdomadaire
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  system.stateVersion = "24.05";
}
