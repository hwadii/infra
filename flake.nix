{
  description = "Wadii's NixOS configuration";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable-small";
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
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      disko,
      nixos-hardware,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      pkgs-unstable = import nixpkgs-unstable { inherit system; };
    in
    {
      nixosConfigurations.caraxes = nixpkgs.lib.nixosSystem {
        inherit system;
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
            home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
          }
        ];
      };

      nixosConfigurations.sheepstealer = nixpkgs.lib.nixosSystem {
        inherit system;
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
            home-manager.extraSpecialArgs = { inherit pkgs-unstable; };
          }
        ];
      };

      nixosConfigurations.balerion = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs pkgs-unstable; };
        modules = [
          disko.nixosModules.disko
          ./hosts/balerion/configuration.nix
          ./modules/server
        ];
      };

      # Hetzner Cloud aarch64 VPS (Helsinki), converted from Ubuntu.
      nixosConfigurations.stormcloud = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit inputs; };
        modules = [
          disko.nixosModules.disko
          ./hosts/stormcloud/configuration.nix
        ];
      };

      # In-memory installer used to kexec the VPS into NixOS.
      # See hosts/stormcloud/installer.nix.
      nixosConfigurations.stormcloud-installer = nixpkgs.lib.nixosSystem {
        system = "aarch64-linux";
        specialArgs = { inherit inputs; };
        modules = [ ./hosts/stormcloud/installer.nix ];
      };

      devShells.${system}.default = pkgs.mkShell {
        buildInputs = with pkgs; [
          just
          nil
          nixpkgs-fmt
        ];
      };
    };
}
