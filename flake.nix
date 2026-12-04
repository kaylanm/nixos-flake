{
  nixConfig = {
    extra-substituters = [ "https://cache.numtide.com" ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs?ref=nixos-unstable";
    nixpkgs-master.url = "github:NixOS/nixpkgs?ref=master";
    llm-agents.url = "github:numtide/llm-agents.nix";

    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs-unstable";

    rex-rune.url = "github:shuv1337/rex-rune/v0.16.2";

    home-manager.url = "github:nix-community/home-manager?ref=release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    home-manager-unstable.url = "github:nix-community/home-manager";
    home-manager-unstable.inputs.nixpkgs.follows = "nixpkgs-unstable";

    nix-darwin.url = "github:LnL7/nix-darwin?ref=nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";

    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware";
    nixos-hardware.inputs.nixpkgs.follows = "nixpkgs-unstable";

    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=v0.7.0";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    colmena.url = "github:zhaofengli/colmena";
    colmena.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixpkgs-master,
      nix-darwin,
      nixos-hardware,
      nix-flatpak,
      home-manager,
      home-manager-unstable,
      sops-nix,
      ...
    }@inputs:
    let
      modules = import ./modules/top-level/all-modules.nix { inherit (nixpkgs) lib; };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    rec {
      packages = forAllSystems (
        system:
        import ./pkgs {
          callPackage = nixpkgs.legacyPackages.${system}.callPackage;
        }
        // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
          tono = nixpkgs-unstable.legacyPackages.${system}.callPackage ./pkgs/tono/package.nix { };
        }
        // nixpkgs.lib.optionalAttrs (system == "x86_64-linux" || system == "aarch64-linux") {
          inherit (inputs.rex-rune.packages.${system}) rex-rune;
        }
      );

      overlays.default = import ./overlays/default.nix;

      darwinConfigurations = {
        covenant = nix-darwin.lib.darwinSystem {
          system = "aarch64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/covenant/configuration.nix
            # home-manager.darwinModules.home-manager
          ]
          ++ modules.darwin;
        };

        nostromo = nix-darwin.lib.darwinSystem {
          system = "x86_64-darwin";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/nostromo/configuration.nix
            # home-manager.darwinModules.home-manager
          ]
          ++ modules.darwin;
        };
      };

      nixosConfigurations = {
        elite1 = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/elite1/configuration.nix
            nix-flatpak.nixosModules.nix-flatpak
            # home-manager.nixosModules.home-manager
          ]
          ++ modules.nixos;
        };

        elite2 = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/elite2/configuration.nix
            # home-manager.nixosModules.home-manager
          ]
          ++ modules.nixos;
        };

        h2plus = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/h2plus/configuration.nix
          ]
          ++ modules.nixos;
        };

        optiplex1 = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/optiplex1/configuration.nix
            # sops-nix.nixosModules.sops
          ]
          ++ modules.nixos;
        };

        optiplex2 = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/optiplex2/configuration.nix
            # sops-nix.nixosModules.sops
          ]
          ++ modules.nixos;
        };

        optiplex3 = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/optiplex3/configuration.nix
            # sops-nix.nixosModules.sops
          ]
          ++ modules.nixos;
        };

        auriga-nixos = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/auriga-nixos/configuration.nix
            # home-manager.nixosModules.home-manager
          ]
          ++ modules.nixos;
        };

        auriga = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/auriga/configuration.nix
            # home-manager.nixosModules.home-manager
          ]
          ++ modules.nixos;
        };

        pi4 = nixpkgs.lib.nixosSystem {
          system = "aarch64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/pi4/configuration.nix
            ./modules/by-name/fl/flake-auto-upgrade/nixos-module.nix
            ./modules/by-name/un/unstable/module.nix
            nixos-hardware.nixosModules.raspberry-pi-4
          ];
        };

        ryan-linux-pc = nixpkgs-unstable.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit inputs; };
          modules = [
            ./hosts/ryan-linux-pc/configuration.nix
            ./modules/by-name/fl/flake-auto-upgrade/nixos-module.nix
            nix-flatpak.nixosModules.nix-flatpak
          ]
          ++ modules.nixos;
        };
      };

      colmena = {
        meta = {
          nixpkgs = import nixpkgs {
            system = "x86_64-linux";
            overlays = [ ];
          };
        };
      }
      // builtins.mapAttrs (name: value: { imports = value._module.args.modules; }) nixosConfigurations;

      hmModules = {
        mike = {
          imports = [ ./home-manager/mike/home.nix ] ++ modules.home;
          specialArgs = { inherit inputs; };
          # _module.args = { inherit inputs; };
        };
      };
    };
}
