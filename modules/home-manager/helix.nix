{ config, pkgs, ... }:

{
  # ==========================================
  # HELIX
  # ==========================================
  programs.helix = {
    enable = true;
    defaultEditor = true;

    settings = {
      theme = "dms";

      editor = {
        line-number = "relative";
        shell = [ "zsh" "-c" ];

        auto-save = {
          focus-lost = true;
          after-delay = {
            enable = true;
            timeout = 3000;
          };
        };

        statusline = {
          left = [ "mode" "separator" "file-name" "spacer" "version-control" "spacer" "spinner" ];
          center = [ ];
          right = [ "diagnostics" "selections" "position" ];
          separator = "┃";
          mode = {
            normal = "NORMAL";
            insert = "INSERT";
            select = "SELECT";
          };
        };

        cursor-shape = {
          normal = "block";
          insert = "bar";
          select = "underline";
        };

        whitespace.render = {
          space = "none";
          tab = "all";
          newline = "none";
        };

        indent-guides = {
          render = true;
          character = "▏";
          skip-levels = 1;
        };
      };
    };

    extraPackages = with pkgs; [
      nil
      nixfmt # Standard officiel pour le formatage Nix
      bash-language-server
      marksman
      rust-analyzer
      rustfmt
      jdt-language-server
      pyright
      ruff
      sqls   # Serveur de langage SQL autonome (autocomplétion & syntaxe sans serveur BD)
      sleek  # Formateur SQL rapide
    ];

    languages = {
      language-server.pyright = {
        command = "pyright-langserver";
        args = [ "--stdio" ];
      };

      language-server.sqls = {
        command = "sqls";
      };

      language = [
        {
          name = "python";
          language-servers = [ "pyright" "ruff" ];
          auto-format = true;
        }
        {
          name = "sql";
          language-servers = [ "sqls" ];
          formatter = {
            command = "sleek";
          };
          auto-format = true;
          file-types = [ "sql" "ddl" "dml" ];
        }
      ];
    };
  };

  # Indentation automatique Tree-sitter pour le SQL dans Helix
  xdg.configFile."helix/runtime/queries/sql/indents.scm".text = ''
    [
      "("
    ] @indent

    [
      ")"
    ] @outdent
  '';

  # Coloration syntaxique complète avec support Oracle SQL (Varchar2, number, etc.)
  xdg.configFile."helix/runtime/queries/sql/highlights.scm".source = ./sql-highlights.scm;
}
