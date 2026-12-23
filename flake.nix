{
  description = "finix flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    # finix.url = "github:deathbymanatee/finix/modules/eudev";
    # finix.url = "git+file:///home/ryan/Projects/Nix/finix-fork";
    finix.url = "github:finix-community/finix";
    helium-flake.url = "github:oxcl/nix-flake-helium-browser";
    helium-flake.inputs.nixpkgs.follows = "nixpkgs";
    community-modules.url = "github:finix-community/community-modules";
    infuse = {
      url = "git+https://codeberg.org/amjoseph/infuse.nix";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      finix,
      community-modules,
      helium-flake,
      infuse,
      ...
    }:
    let
      pkgs = import nixpkgs {
        gcc.arch = "znver3";
        gcc.tune = "znver3";
        # system = "x86_64-unknown-linux-musl";
        system = "x86_64-linux";
        config.allowUnfree = true;
        config.permittedInsecurePackages = [
          "minio-2025-10-15T17-29-55Z"
        ];
        overlays =
          let
            infuse = (import (inputs.infuse + "/default.nix") { lib = nixpkgs.lib; }).v1.infuse;
          in
          [
            (import ./overlay.nix { inherit infuse; })
            helium-flake.overlays.default
          ];
      };

      mkSystem =
        hostname:
        finix.lib.finixSystem {
          inherit (pkgs) lib;
          specialArgs = {
            modulesPath = toString nixpkgs + "/nixos/modules";
            inherit inputs;
          };

          modules = [
            {
              nixpkgs.pkgs = nixpkgs.lib.mkDefault pkgs;
              environment.systemPackages = [ pkgs.helium ];
            }
            { networking.hostName = hostname; }
            (./finix/hosts/${hostname}/configuration.nix)
            (./finix/configs)
            (./finix/modules)
          ];
        };

    in
    {
      nixosConfigurations = {
        home-desktop = mkSystem "home-desktop";
        thinkpad-e14 = mkSystem "thinkpad-e14";
        framework-13 = mkSystem "framework-13";
      };
    };
}
