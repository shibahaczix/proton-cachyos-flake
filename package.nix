{
  stdenv,
  fetchurl,
  unzip,
  gnutar,
  lib,
}: let
  sources = builtins.fromJSON (builtins.readFile ./sources.json);
  url =
    "https://nightly.link/CachyOS/proton-cachyos/actions/runs/"
    + sources.action
    + "/"
    + sources.version
    + ".tar.xz.zip";
  displayName = "Proton-CachyOS Latest Action";
in
  stdenv.mkDerivation {
    pname = "proton-cachyos-latest-action";
    version = sources.version;

    src = fetchurl {
      inherit url;
      sha256 = sources.sha256;
    };

    nativeBuildInputs = [unzip gnutar];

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

    meta = {
      description = "Latest CI-built release of proton-cachyos";
      license = lib.licenses.bsd3;
      platforms = ["x86_64-linux"];
    };
  }
