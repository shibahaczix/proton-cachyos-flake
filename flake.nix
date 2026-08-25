{
  description = "Latest action release of proton-cachyos";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};
  in {
    packages.${system}.default = pkgs.callPackage ./package.nix {};

    overlays.default = final: prev: {
      proton-cachyos-latest-action = final.callPackage ./package.nix {};
    };
  };
}
