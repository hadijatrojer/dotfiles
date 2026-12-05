{
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;

  personalPackages = [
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
      lazygit
      gnumake
      just
      gcc
      binutils
      stow

      # Shell & editor utilities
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
      zk
      zoxide

      # Runtimes & utilities
      nodejs
      python3
      rsync
      sqlite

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
