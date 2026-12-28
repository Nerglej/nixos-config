{
  description = "Williams NixOS flake";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    hjem.url = "github:feel-co/hjem";
    hjem.inputs.nixpkgs.follows = "nixpkgs";
    hjem.inputs.nix-darwin.follows = "";

    preservation.url = "github:nix-community/preservation";

    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";

    nur.url = "github:nix-community/NUR";
    nur.inputs.nixpkgs.follows = "nixpkgs";
    nur.inputs.flake-parts.follows = "flake-parts";

    alejandra.url = "github:kamadorueda/alejandra/3.1.0";
    alejandra.inputs.nixpkgs.follows = "nixpkgs";

    nvf.url = "github:notashelf/nvf/v26.07";
    nvf.inputs.nixpkgs.follows = "nixpkgs";

    mango.url = "github:Nerglej/mango";
    mango.inputs.nixpkgs.follows = "nixpkgs-unstable";
    mango.inputs.flake-parts.follows = "flake-parts";

    noctalia.url = "github:noctalia-dev/noctalia?tag=v5.0.1";
    noctalia.inputs.nixpkgs.follows = "nixpkgs";

    noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    noctalia-greeter.inputs.nixpkgs.follows = "nixpkgs";

    msga.url = "github:punarinta/make-slack-great-again";
    msga.inputs.nixpkgs.follows = "nixpkgs";

    nixos-ddcci-nvidia.url = "github:poogas/nixos-ddcci-nvidia";
    nixos-ddcci-nvidia.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      ...
    }:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } ({
      imports = [
        inputs.flake-parts.flakeModules.modules

        ./hosts
        ./bridges

        ./nixos-modules
        ./hjem-modules
        ./modules
      ];

      systems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-linux"
        # "aarch64-darwin" # Not supported by alejandra for some reason
        "i686-linux"
      ];

      perSystem =
        { lib, system, ... }:
        {
          # Formatter for nix files
          formatter = inputs.alejandra.defaultPackage."${system}";

          _module.args.pkgs = import inputs.nixpkgs {
            inherit system;
            overlays = lib.attrValues self.overlays;
            config.allowUnfree = true;
          };
        };

      flake = {
        overlays = import ./overlays { inherit inputs; };
      };
    });
}
