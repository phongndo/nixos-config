{
  description = "dp's personal Nix configuration";

  inputs = {
    # Unstable, but advanced only after NixOS's own tests pass.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    determinate-nix = {
      url = "https://flakehub.com/f/DeterminateSystems/nix-src/3.24.5";
      # Match the dependency revision tested by this Determinate release.
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/f68407657ad294471eb4b2e65d193df26edf729f";
    };

    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/preview.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    direnv-instant = {
      url = "github:Mic92/direnv-instant";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      ...
    }@inputs:
    let
      inherit (nixpkgs) lib;
      hosts = import ./hosts.nix;
      specialArgs = { inherit hosts inputs; };
      systems = [
        "aarch64-darwin"
        "x86_64-linux"
      ];

      shared =
        homeModule:
        { config, pkgs, ... }:
        {
          nixpkgs.config.allowUnfree = true;
          system.configurationRevision = self.rev or self.dirtyRev or null;

          # Trust the other host by name and tailnet address.
          programs.ssh.knownHosts = lib.mapAttrs (_: host: {
            extraHostNames = [ host.address ];
            publicKey = host.hostKey;
          }) (removeAttrs hosts [ config.networking.hostName ]);

          home-manager = {
            useUserPackages = true;
            extraSpecialArgs = { inherit hosts inputs; };
            users.dp = {
              imports = [
                ./home
                homeModule
              ];
              nixpkgs.config.allowUnfree = true;
            };
          };
        };
    in
    {
      darwinConfigurations.y = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        inherit specialArgs;
        modules = [
          ./machines/darwin
          ./users/dp/darwin.nix
          home-manager.darwinModules.home-manager
          (shared ./home/darwin.nix)
        ];
      };

      darwinConfigurations.a = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        inherit specialArgs;
        modules = [
          ./machines/darwin/mini.nix
          ./users/dp/shell.nix
          home-manager.darwinModules.home-manager
          (shared ./home/mini.nix)
        ];
      };

      nixosConfigurations.z = lib.nixosSystem {
        system = "x86_64-linux";
        inherit specialArgs;
        modules = [
          ./machines/nixos
          ./users/dp/nixos.nix
          home-manager.nixosModules.home-manager
          (shared ./home/linux.nix)
        ];
      };

      formatter = lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
