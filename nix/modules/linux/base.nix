{ pkgs, ... }:

{
  # Bootloader & kernel
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Hardware & firmware
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;
  hardware.bluetooth.enable = true;
  services.fwupd.enable = true;

  # Keep /tmp disk-backed for large builds and clear it on boot.
  boot.tmp.cleanOnBoot = true;

  # Storage hygiene (Btrfs + SSD)
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
  };
  services.fstrim.enable = true;
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "root-drift";
      runtimeInputs = with pkgs; [
        btrfs-progs
        rsync
        util-linux
      ];
      text = builtins.readFile ../../scripts/root-drift.sh;
    })
  ];
  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # Flakes, store optimisation & GC
  nix.channel.enable = false;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.optimise.automatic = true;
  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 14d --keep 5";
    };
  };

  services.tailscale.enable = true;

  # Shell, per-repo dev shells & daemonless rootless containers (for ephemeral
  # `podman run --rm` distro package builds/tests, or repo-scoped distrobox).
  programs.zsh.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  virtualisation.podman.enable = true;

  # Minimal dynamic loader shim for uvx/npx (Makefile), pi/@mu-crew native npm
  # addons (better-sqlite3), and tmux-fingers-rs.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      libffi
      sqlite
    ];
  };

  # Ensure ~/.local/bin and NixOS system binaries are on PATH for systemd --user
  # services (waybar scripts, swaybg, swayidle, museum) and graphical sessions.
  # environment.localBinInPath only affects login shells, and systemd --user
  # starts with only the bare /usr/bin PATH before environment.d is applied.
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    PATH = [ "$HOME/.local/bin" ];
  };
  environment.etc."environment.d/10-local-bin.conf".text = ''
    PATH=$HOME/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin:$PATH
  '';

  # Networking
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;
  };
  networking.firewall.enable = true;

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  services.resolved = {
    enable = true;
    settings.Resolve.ResolveUnicastSingleLabel = "yes";
  };

  # Power button suspends on short press, powers off on long press.
  services.logind.settings.Login = {
    HandlePowerKey = "suspend";
    HandlePowerKeyLongPress = "poweroff";
  };
}
