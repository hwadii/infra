{
  description = "Wadii's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils.url = "github:numtide/flake-utils";
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      disko,
      nixos-hardware,
      flake-utils,
      hermes-agent,
      ...
    }:
    {
      nixosConfigurations.caraxes = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          ./hosts/caraxes/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.wadii = {
              imports = [ ./modules ];
            };
            home-manager.extraSpecialArgs = {
              pkgs-unstable = import nixpkgs-unstable { system = "x86_64-linux"; };
            };
          }
        ];
      };

      nixosConfigurations.sheepstealer = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          nixos-hardware.nixosModules.framework-intel-core-ultra-series3
          ./hosts/sheepstealer/configuration.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.wadii = {
              imports = [ ./modules ];
            };
            home-manager.extraSpecialArgs = {
              pkgs-unstable = import nixpkgs-unstable { system = "x86_64-linux"; };
            };
          }
        ];
      };

      nixosConfigurations.sheepstealer-installer = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit self; };
        modules = [
          "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
          ./hosts/sheepstealer/installer.nix
        ];
      };

      nixosConfigurations.balerion = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          pkgs-unstable = import nixpkgs-unstable { system = "x86_64-linux"; };
        };
        modules = [
          disko.nixosModules.disko
          hermes-agent.nixosModules.default
          ./hosts/balerion/configuration.nix
          ./modules/lab
        ];
      };

      nixosConfigurations.stormcloud = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = {
          inherit inputs;
          pkgs-unstable = import nixpkgs-unstable { system = "aarch64-linux"; };
        };
        modules = [
          disko.nixosModules.disko
          ./hosts/stormcloud/configuration.nix
          ./modules/vps
        ];
      };

    }
    //
      flake-utils.lib.eachSystem
        [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ]
        (
          system:
          let
            pkgs = nixpkgs.legacyPackages.${system};
          in
          {
            formatter = pkgs.nixfmt;

            devShells.default = pkgs.mkShell {
              buildInputs = with pkgs; [
                just
                nil
                nixfmt
                nixos-rebuild
              ];
            };
          }
        );
}
