{
  inputs,
  lib,
  pkgs,
}:

let
  t3Release = lib.findFirst (match: match != null) (throw "T3 checksums lack a Linux x64 CLI") (
    map (builtins.match "^([0-9a-f]{64})[[:space:]]+\\*?(t3-([0-9][^[:space:]]*)-linux-x64\\.tar\\.gz)$") (
      lib.splitString "\n" (builtins.readFile inputs.t3code-sums)
    )
  );
in
pkgs.stdenvNoCC.mkDerivation rec {
  pname = "t3-cli";
  version = builtins.elemAt t3Release 2;
  src = pkgs.fetchurl {
    url = "https://github.com/pingdotgg/t3code/releases/download/v${version}/${builtins.elemAt t3Release 1}";
    sha256 = builtins.elemAt t3Release 0;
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
