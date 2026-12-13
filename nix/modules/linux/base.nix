{ pkgs, ... }:

let
  ghNix = pkgs.writeShellApplication {
    name = "gh-nix";
    runtimeInputs = [ pkgs.gh ];
    text = ''
      optional=0
      if [[ "''${1:-}" == --allow-unauthenticated ]]; then
        optional=1
        shift
      fi
      case "''${1:-}" in
        nix) executable=${pkgs.nix}/bin/nix ;;
        nh) executable=${pkgs.nh}/bin/nh ;;
        *) printf 'usage: gh-nix nix|nh [args...]\n' >&2; exit 2 ;;
      esac
      if (( EUID == 0 )); then
        printf 'gh-nix must run as your normal user.\n' >&2
        exit 2
      fi
      shift

      nix_config="''${NIX_CONFIG:-}"
      if [[ "$nix_config" != *github.com=* ]]; then
        if token=$(gh auth token --hostname github.com 2>/dev/null) && [[ -n "$token" ]]; then
          newline=$'\n'
          nix_config="''${nix_config:+$nix_config$newline}extra-access-tokens = github.com=$token"
        elif (( optional )); then
          printf 'gh-nix: continuing without a GitHub token.\n' >&2
        else
          printf 'gh-nix: no GitHub token available. Run gh auth login.\n' >&2
          exit 1
        fi
      fi

      # nh must keep the token out of sudo's environment arguments.
      NH_PRESERVE_ENV=0 NIX_CONFIG="$nix_config" exec "$executable" "$@"
    '';
  };
  nixSync = pkgs.writeShellApplication {
    name = "nix-sync";
    runtimeInputs = [
      ghNix
      pkgs.coreutils
      pkgs.systemd
    ];
    text = ''
      dry_run=0
      for arg in "$@"; do
        case "$arg" in
          --) break ;;
          -n|--dry|-h|--help) dry_run=1 ;;
          -u|--update)
            # Refresh mutable release URLs even when the fetch cache is warm.
            export NIX_CONFIG="''${NIX_CONFIG:+$NIX_CONFIG"$'\n'"}tarball-ttl = 0"
            ;;
        esac
      done

      rex_bin=/run/current-system/sw/bin/rex
      before_rex=$("$rex_bin" version 2>/dev/null | head -n1 || true)
      switch_status=0
      gh-nix --allow-unauthenticated nh os switch "''${NIX_FLAKE:-$HOME/dotfiles/nix}" "$@" ||
        switch_status=$?

      if (( ! dry_run )); then
        systemctl --user --failed --no-legend --no-pager || true
        after_rex=$("$rex_bin" version 2>/dev/null | head -n1 || true)
        if [[ -n "$before_rex" && -n "$after_rex" && "$before_rex" != "$after_rex" ]]; then
          printf 'Rex upgraded from %s to %s. Restart rex.service once its sessions are closed.\n' \
            "$before_rex" "$after_rex"
        fi
      fi
      exit "$switch_status"
    '';
  };
in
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
    ghNix
    nixSync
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

  # Shell, per-repo dev shells and rootless containers.
  programs.zsh.enable = true;
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  virtualisation.podman.enable = true;

  # Dynamic loader for native binaries installed outside Nix.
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

  # Power management (matches Fedora's balanced default + PPD D-Bus API).
  services.tuned = {
    enable = true;
    ppdSupport = true;
  };

  # Power button suspends on short press, powers off on long press.
  services.logind.settings.Login = {
    HandlePowerKey = "suspend";
    HandlePowerKeyLongPress = "poweroff";
  };
}
