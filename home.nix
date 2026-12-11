{ config, pkgs, lib, ... }:

{
  home.username = "harpocrate";
  home.homeDirectory = "/home/harpocrate";
  home.stateVersion = "24.05";

  imports = [
    ./modules/home-manager/apps.nix
    ./modules/home-manager/kitty.nix
    ./modules/home-manager/services.nix
    ./modules/home-manager/GestionGithub.nix
    ./modules/home-manager/helix.nix
    ./modules/home-manager/shell.nix
  ];

  programs.home-manager.enable = true;

  services.udiskie = {
    automount = true;
    enable = true;
    tray = "auto";
  };

  programs.neovim = {
    enable = true;
    defaultEditor = false;
    withRuby = false;
    withPython3 = false;
    extraPackages = with pkgs; [
      # base NvChad / Telescope / treesitter
      wl-clipboard ripgrep fd gcc gnumake unzip git tree-sitter nodejs lazygit

      # Lua (config NvChad)
      lua-language-server stylua

      # Nix
      nixd nixfmt

      # Shell
      bash-language-server shellcheck shfmt

      # Web / JSON / CSS / HTML
      vscode-langservers-extracted typescript-language-server prettier

      # Python, C/C++, Markdown (à adapter à tes langages)
      pyright ruff clang-tools marksman
    ];
  };

  xdg.configFile."nvim/init.lua".enable = lib.mkForce false;

  # Configuration Niri (sauvegardée et versionnée sous Git)
  xdg.configFile."niri/config.kdl".source = ./modules/home-manager/niri-config.kdl;

  # Matugen : paquet + configuration manuelle (pas de module home-manager)
  home.packages = [ pkgs.matugen ];

  xdg.configFile."matugen/config.toml".text = ''
    [config]

    [templates.neovim]
    input_path = '${./nvim-colors.json}'
    output_path = '${config.home.homeDirectory}/.cache/matugen/nvim-colors.json'
    post_hook = 'pkill -SIGUSR1 nvim'

    [templates.tuios]
    input_path = '${./tuios-theme.json}'
    output_path = '${config.home.homeDirectory}/.config/tuios/themes/dms.json'
    post_hook = 'tuios theme reload'

    [templates.helix]
    input_path = '${./helix-theme.toml}'
    output_path = '${config.home.homeDirectory}/.config/helix/themes/dms.toml'
  '';

  # Dossier des thèmes TUIOS et Helix (matugen y écrit les thèmes dms)
  home.activation.createCustomThemeDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${config.home.homeDirectory}/.config/tuios/themes"
    run mkdir -p "${config.home.homeDirectory}/.config/helix/themes"
  '';

  # Associations de fichiers / liens.
  # Le schéma antigravity:// permet au navigateur de renvoyer vers le Hub
  # après la connexion Google.
  xdg.configFile."mimeapps.list".force = true;
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "x-scheme-handler/http"        = "firefox.desktop";
      "x-scheme-handler/https"       = "firefox.desktop";
      "text/html"                    = "firefox.desktop";
      "x-scheme-handler/antigravity" = "antigravity.desktop";
      "inode/directory"              = "dev.duxlabs.files.desktop";
    };
  };
}