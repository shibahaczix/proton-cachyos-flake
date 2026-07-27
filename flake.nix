{
  description = "Latest action release of proton-cachyos";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {inherit system;};

    sources = builtins.fromJSON (builtins.readFile ./sources.json);

    url =
      "https://nightly.link/CachyOS/proton-cachyos/actions/runs/"
      + sources.action
      + "/"
      + sources.version
      + ".tar.xz.zip";

    displayName = "Proton-CachyOS Latest Action";
  in {
    packages.${system}.default = pkgs.stdenv.mkDerivation {
      pname = "proton-cachyos-latest-action";
      version = sources.version;

      src = pkgs.fetchurl {
        inherit url;
        sha256 = sources.sha256;
      };

      nativeBuildInputs = with pkgs; [unzip gnutar];

      unpackPhase = ''
        mkdir raw
        unzip -q "$src" -d raw
        TAR_FILE=$(find raw -maxdepth 1 -name '*.tar.xz' | head -1)
        if [ -z "$TAR_FILE" ]; then
          echo "ERROR: no .tar.xz found in artifact zip" >&2
          exit 1
        fi
        mkdir extracted
        tar -xf "$TAR_FILE" -C extracted
        EXTRACTED_DIR=$(ls extracted | head -1)
        rm -rf raw
        sourceRoot="extracted/$EXTRACTED_DIR"
      '';

      installPhase = ''
        mkdir -p "$out"
        cp -r . "$out/"

        cat > "$out/compatibilitytool.vdf" <<VDF
        "compatibilitytools"
        {
          "compat_tools"
          {
            "${displayName}"
            {
              "install_path" "."
              "display_name" "${displayName}"
              "from_oslist" "windows"
              "to_oslist" "linux"
            }
          }
        }
        VDF

        VERSION=$(echo "${sources.version}" \
          | sed -E 's/proton-cachyos-([0-9]+\.[0-9]+-[0-9]+)-.*/cachyos-\1-slr/')

        echo "${sources.action} $VERSION" > "$out/version"
      '';

      dontFixup = true;
      dontStrip = true;
      dontPatchELF = true;
    };
  };
}
