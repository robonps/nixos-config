{
  description = "System NixOS Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    wallpaper-engine = {
      url = "git+https://github.com/WallpaperEngineLover/linux-wallpaperengine-kde.git?submodules=1&shallow=1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-vscode-extensions = {
      url = "github:nix-community/nix-vscode-extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };


    hytale-launcher = {
      url = "github:TNAZEP/HytaleLauncherFlake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nix-vscode-extensions,
    hytale-launcher,
    nix-flatpak,
    plasma-manager,
    ...
  } @ inputs: {
    nixosConfigurations.FastBoi = nixpkgs.lib.nixosSystem {

      specialArgs = { inherit inputs; };

      modules = [
        ./hosts/FastBoi/system.nix
        nix-flatpak.nixosModules.nix-flatpak

        ({ config, pkgs, ... }: {
          nixpkgs.overlays = [
            inputs.nix-vscode-extensions.overlays.default
            #(import ./overlays/orca-slicer-nvidia.nix)
          ];
        })

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.users.robert = ./hosts/FastBoi/user.nix;

          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
    nixosConfigurations.ThinkingBoi = nixpkgs.lib.nixosSystem {

      specialArgs = { inherit inputs; };

      modules = [
        nix-flatpak.nixosModules.nix-flatpak
        ./hosts/ThinkingBoi/system.nix

        ({ config, pkgs, ... }: {
          nixpkgs.overlays = [
            inputs.nix-vscode-extensions.overlays.default
          ];
        })

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;

          home-manager.users.robert = ./hosts/ThinkingBoi/user.nix;

          home-manager.extraSpecialArgs = { inherit inputs; };
        }
      ];
    };
  };
}
