{
  inputs,
  lib,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;

  t3Cli = import ../pkgs/t3-cli.nix { inherit inputs lib pkgs; };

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
