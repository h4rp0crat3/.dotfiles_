{ config, pkgs, ... }:

{
  # ==========================================
  # DIRENV + NIX-DIRENV
  # ==========================================
  # Charge automatiquement les environnements de dev isolés (devShells)
  # dès que vous entrez dans un dossier de projet avec un flake.nix ou shell.nix
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # ==========================================
  # FZF (Recherche interactive)
  # ==========================================
  # Ctrl+R : historique de commandes fuzzy
  # Ctrl+T : recherche et sélection de fichiers
  # Alt+C  : navigation rapide dans les sous-dossiers
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidget.command = "fd --type f --hidden --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --exclude .git";
  };

  # ==========================================
  # ZSH (Alias et configuration utilisateur)
  # ==========================================
  programs.zsh = {
    enable = true;

    shellAliases = {
      # Raccourcis NixOS pratiques
      nrs = "sudo nixos-rebuild switch --flake ~/.dotfiles#AsusNeven";
      nrt = "sudo nixos-rebuild test --flake ~/.dotfiles#AsusNeven";
      nfu = "nix flake update --flake ~/.dotfiles";
      ngc = "nix-collect-garbage -d && sudo nix-collect-garbage -d";

      # Navigation et commandes courantes
      ll = "ls -la";
      la = "ls -A";
      l = "ls -CF";
      ".." = "cd ..";
      "..." = "cd ../..";
    };

    history = {
      size = 10000;
      save = 10000;
      share = true;
    };
  };
}
