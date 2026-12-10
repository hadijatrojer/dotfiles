{
  inputs,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;

  t3Release = lib.findFirst (match: match != null) (throw "T3 checksums lack a Linux x64 CLI") (
    map (builtins.match "^([0-9a-f]{64})[[:space:]]+\\*?(t3-([0-9][^[:space:]]*)-linux-x64\\.tar\\.gz)$") (
      lib.splitString "\n" (builtins.readFile inputs.t3code-sums)
    )
  );
  t3Cli = pkgs.stdenvNoCC.mkDerivation rec {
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
  };

  personalPackages = [
    t3Cli
    inputs.vtmux.packages.${system}.vtmux-as-tmux
    inputs.debrief.packages.${system}.default
    inputs.mdroots.packages.${system}.default
    inputs.ramble.packages.${system}.default
  ];

  # Fast-moving CLI tools track unstable independently of the host.
  unstablePackages = with pkgs-unstable; [
    codex
    jujutsu
    neovim
    pi-coding-agent
    uv
    yazi
  ];
in
{
  environment.systemPackages =
    personalPackages
    ++ unstablePackages
    ++ (with pkgs; [
      # VCS & core
      git
      git-lfs
      gh
      stow

      # Shell & editor utilities
      bat
      btop
      eza
      fastfetch
      fd
      fzf
      gdu
      ripgrep
      tree-sitter
      zoxide

      # Runtimes & utilities
      python3
      rsync

      # Media, cloud & hardware diagnostics
      imagemagick
      rclone
      fuse3
      lm_sensors
      smartmontools
      vulkan-tools
      bluetui
    ]);
}
