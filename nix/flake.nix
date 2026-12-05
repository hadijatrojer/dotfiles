{
  description = "NixOS configuration for gardenpc";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Compositors / lockscreen (follow host nixpkgs so glibc/Mesa match /run/opengl-driver)
    swayward = {
      url = "github:swayward-wm/swayward/a93614a59f0e980e64d4a6d0d75f93a35cbb107a";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    swaywardlock = {
      url = "github:swayward-wm/swaywardlock/8516168c546f48c0901d6469f48e080b1468a3b4";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    luciole = {
      url = "github:noctalia-dev/luciole";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Personal CLI flakes
    vtmux = {
      url = "github:martintrojer/vtmux";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    debrief = {
      url = "github:martintrojer/debrief";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mdroots = {
      url = "github:martintrojer/mdroots";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ramble = {
      url = "github:martintrojer/ramble";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixpkgs-unstable, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      nixosConfigurations.gardenpc = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs pkgs-unstable; };
        modules = [
          ./modules/cli.nix
          ./modules/fonts.nix
          ./modules/linux/base.nix
          ./modules/linux/desktop.nix
          ./modules/linux/gaming.nix
          ./hosts/gardenpc
        ];
      };
    };
}
