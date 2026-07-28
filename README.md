Usage:
```nix
programs.steam = {
  enable = true;
  extraCompatPackages = [
    inputs.proton-cachyos.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
};
```
