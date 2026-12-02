{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    git
    git-lfs
    gnumake
    gcc
    binutils
    stow
    tmux
    neovim
    ripgrep
    fd
    fzf
    codex
    nodejs
    python3
    rsync
    sqlite
    uv
    imagemagick
    rclone
    fuse3
    lm_sensors
    smartmontools
    vulkan-tools
  ];
}
