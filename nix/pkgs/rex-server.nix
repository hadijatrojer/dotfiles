{
  inputs,
  lib,
  pkgs,
}:

let
  rexRelease = builtins.fromJSON (builtins.readFile inputs.rex-release);
  rexArtifact = lib.findFirst (
    artifact: artifact.filename == "rex-linux-amd64.tar.gz"
  ) (throw "Rex stable release has no Linux amd64 archive") rexRelease.artifacts;
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "rex-server";
  inherit (rexRelease) version;
  src = pkgs.fetchurl {
    url = rexArtifact.downloadUrl;
    inherit (rexArtifact) sha256;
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
