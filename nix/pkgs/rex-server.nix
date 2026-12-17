{ pkgs }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "rex-server";
  version = "1.0.1";
  src = pkgs.fetchurl {
    url = "https://blob.superlogical.com/download/rex/stable/fd6318a2a8b1aeb29f554dc25d55aaaa8febbdb0/rex-linux-amd64.tar.gz";
    sha256 = "5edbd023e837b88cc376b547ac0c8408091930ba61cb941e5b429da1e22a19ac";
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
