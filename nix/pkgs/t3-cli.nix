{ pkgs }:

let
  release = builtins.fromJSON (builtins.readFile ../manifests/t3code.json);
in
pkgs.stdenvNoCC.mkDerivation rec {
  pname = "t3-cli";
  inherit (release) version;
  src = pkgs.fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/${release.filename}";
    inherit (release) sha256;
  };
  nativeBuildInputs = [ pkgs.autoPatchelfHook ];
  buildInputs = [ pkgs.stdenv.cc.cc.lib ];
  autoPatchelfIgnoreMissingDeps = [
    "libc.musl-x86_64.so.1"
    "libc.musl-aarch64.so.1"
    "libvulkan.so.1"
  ];
  dontConfigure = true;
  dontBuild = true;
  # The executable carries an appended runtime payload.
  dontStrip = true;
  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/t3" "$out/bin"
    cp -a . "$out/lib/t3/"
    ln -s ../lib/t3/t3 "$out/bin/t3"
    runHook postInstall
  '';
  meta.mainProgram = "t3";
}
