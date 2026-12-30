{ pkgs }:

let
  release = builtins.fromJSON (builtins.readFile ../manifests/rex.json);
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "rex-server";
  inherit (release) version;
  src = pkgs.fetchurl {
    inherit (release) url sha256;
  };
  sourceRoot = ".";
  nativeBuildInputs = [ pkgs.autoPatchelfHook ];
  dontConfigure = true;
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 rex "$out/bin/rex"
    ln -s rex "$out/bin/rex-open"
    runHook postInstall
  '';
}
