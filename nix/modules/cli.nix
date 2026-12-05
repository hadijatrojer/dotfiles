{ inputs, pkgs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;

  personalPackages = [
    inputs.vtmux.packages.${system}.vtmux-as-tmux
    inputs.debrief.packages.${system}.default
    inputs.mdroots.packages.${system}.default
    inputs.ramble.packages.${system}.default
  ];
in
{
  environment.systemPackages =
    personalPackages
    ++ (with pkgs; [
      # VCS & core
      git
      git-lfs
      gh
      jujutsu
      lazygit
      gnumake
      just
      gcc
      binutils
      stow

      # Shell & editor utilities
      neovim
      bat
      btop
      eza
      fastfetch
      fd
      fzf
      gdu
      glow
      ripgrep
      tokei
      tree-sitter
      yazi
      zk
      zoxide

      # Runtimes & agents
      codex
      nodejs
      python3
      rsync
      sqlite
      uv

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
