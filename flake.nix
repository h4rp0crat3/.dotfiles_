{
  description = "Configuration système avec Niri, DMS, Qylock et Home Manager";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Dux Shell (branche 'stable')
    dms = {
      url = "github:duxlabs-dev/dux-shell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Gestionnaire déclaratif de plugins DMS
    dms-plugin-registry = {
      url = "github:duxlabs-dev/dux-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    asus-numberpad-driver.url = "github:asus-linux-drivers/asus-numberpad-driver";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    matugen = {
      url = "github:InioX/matugen";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # TUIOS depuis le dépôt du projet (version 0.10.x, plus récente que nixpkgs)
    tuios.url = "github:Gaurav-Gosain/tuios";

    # Antigravity 2.0 (Hub, CLI, IDE) encapsulé en FHS via Bubblewrap (idéal pour NixOS)
    # Installé via home-manager, voir modules/home-manager/apps.nix
    antigravity = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, dms, home-manager, matugen, ... }@inputs: {
    nixosConfigurations.AsusNeven = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit inputs; };

      modules = [
        ./hosts/AsusNeven/configuration.nix

        inputs.dms.nixosModules.default
        inputs.dms-plugin-registry.nixosModules.default

        {
          nixpkgs.overlays = [
            inputs.asus-numberpad-driver.overlays.default
            (final: prev: {
              asus-numberpad-driver = prev.asus-numberpad-driver.overrideAttrs (old: {
                postPatch = (old.postPatch or "") + ''
                  sed -i '/^backlight_levels = \[/,/^[[:space:]]*\]/c backlight_levels = ["0x41", "0x45", "0x48"]' layouts/up5401ea.py
                '';
              });
            })
          ];
        }

        inputs.asus-numberpad-driver.nixosModules.default

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "backup";
          home-manager.extraSpecialArgs = { inherit inputs; };
          home-manager.users.harpocrate = import ./home.nix;
        }
      ];
    };
  };
}
