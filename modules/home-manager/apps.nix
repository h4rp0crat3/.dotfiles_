{ pkgs, lib, inputs, ... }:
{
  # allowUnfree est déjà activé au niveau système (configuration.nix et flake.nix).
  # On ne le redéfinit pas ici : avec useGlobalPkgs, c'est bientôt interdit.

  home.packages = with pkgs; [
    # --- Utilitaires Wayland / Niri ---
    quickshell      # Fond d'écran instantané (supprime l'écran gris au boot)
    wl-clipboard
    grim
    slurp
    brightnessctl

    # --- Antigravity (FHS encapsulé avec support Chromium/OAuth) ---
    inputs.antigravity.packages.${pkgs.stdenv.hostPlatform.system}.default # Application Hub (commande "antigravity")
    inputs.antigravity.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-cli # commande "agy"
    inputs.antigravity.packages.${pkgs.stdenv.hostPlatform.system}.google-antigravity-ide # IDE (commande "antigravity-ide")

    # --- Applications ---
    vesktop
    spotify
    wpsoffice
    vscode
    mpv
    # Gestionnaire de fichiers géré au niveau système par programs.dux-files (DMS / Dux Files)
    # obs-studio est active au niveau systeme via programs.obs-studio.enable
    vlc
    thunderbird
    obsidian
    rpi-imager
    chromium

    # -- Monter les vidéo ---
    kdePackages.kdenlive
    davinci-resolve

    # --- Base dev & navigation ---
    firefox        # navigateur
    # kitty est gere par programs.kitty dans kitty.nix
    # git est gere par programs.git dans GestionGithub.nix
    unzip
    zip
    gcc
    gnumake

    # --- Quelques outils CLI qui servent tous les jours ---
    ripgrep        # grep en mieux
    # fzf est configure avec integration zsh dans shell.nix
    fd             # find en mieux
    tree           # Ajoute l'option de tree
    fastfetch      # Tous ca pour impressionner les badies ta capté
    oculante

    # --- Fichiers / archives ---
    file-roller

    # --- Pour les machines virtuels
    qemu

  ];
}