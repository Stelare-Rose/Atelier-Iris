{
  description = "NixOS Config Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-release.url = "github:nixos/nixpkgs/release-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    proton-cachy = {
      url = "github:Zariel/proton-cachy.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.home-manager.follows = "home-manager";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    quickshell = {
      url = "git+https://git.outfoxxed.me/quickshell/quickshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-openwhispr = {
      url = "github:jpe-nix/nix-openwhispr?ref=v1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Constellations
    horologium = {
      url = "git+https://git.starrytea.cc/Constellation-Project/Horologium.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Custom Packages / Attachments
    cursor = {
      url = "git+https://git.starrytea.cc/Stelare-Rose/Starry-Cursor.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    atelier-camelia = {
      url = "git+https://git.starrytea.cc/Stelare-Rose/Atelier-Camelia.git";
      flake = false;
    };
    pyxis = {
      url = "github:Stelare-Rose/Pyxis";
      flake = false;
    };

  };
  outputs = {
    self, 
    nixpkgs, 
    nixpkgs-unstable, 
    proton-cachy,
    nix-openwhispr,
    home-manager, 
    sops-nix,
    horologium, 
    cursor,
    atelier-camelia,
    pyxis,
    ... }@inputs: 
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system; 
        config.allowUnfree = true;
        config.android_sdk.accept_license = true;
      };
      unstable = import nixpkgs-unstable {
        inherit system; 
        config.allowUnfree = true;
      };

      # Args
      ctx = {
        inherit
        inputs
        unstable
        ;
        root = self;
      };

      modules = [
        home-manager.nixosModules.default
        sops-nix.nixosModules.sops
        proton-cachy.nixosModules.default
        horologium.nixosModules.default
      ];

      # Helper Methods
      mkHost = path: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit ctx; };
        modules = path ++ modules;
      };
    in
      {
      # Pyxis (non-flake source, plain default.nix)
      # Upstream default.nix expects a pre-built .deb not present in the git tree,
      # so src is overridden with a vendored copy from attachments/
      packages.${system}.pyxis =
        (import (pyxis + "/default.nix") { inherit pkgs; }).overrideAttrs (old: {
          src = ./attachments/pyxis/Pyxis_0.1.0_amd64.deb;
        });
      nixosConfigurations.Selene = mkHost [ ./hosts/selene ];
      nixosConfigurations.Crescent = mkHost [ ./hosts/crescent ]; 
      nixosConfigurations.Copernicus = mkHost [ ./hosts/copernicus ];

      # Stripped VM Configuration
      nixosConfigurations.Nyx = mkHost [ ./hosts/nyx ];
    };
}
