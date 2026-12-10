{
  config,
  lib,
  pkgs,
  ...
}:

let
  mounts = {
    dropbox-personal = "Personal Dropbox";
    dropbox-work = "Work Dropbox";
    gdrive = "GDrive";
  };
  mountService = _: remote: {
    description = "Mount ${remote} with rclone";
    wantedBy = [ "graphical-session.target" ];
    partOf = [ "graphical-session.target" ];
    unitConfig.ConditionUser = "hadijatrojer";
    environment.PATH = lib.mkForce config.security.wrapperDir;
    preStart = ''
      ${pkgs.coreutils}/bin/mkdir -p -- "$HOME/${remote}"
    '';
    serviceConfig = {
      ExecStart = ''${lib.getExe pkgs.rclone} mount "${remote}:" "%h/${remote}" --vfs-cache-mode full --dir-cache-time 5000h --vfs-cache-max-age 5000h'';
      Restart = "on-failure";
      RestartSec = "1min";
    };
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./local-model.nix
  ];

  networking.hostName = "gardenpc";

  systemd.user.services = lib.mapAttrs mountService mounts;

  services.displayManager.noctalia-greeter = {
    cursorTheme.package = pkgs.adwaita-icon-theme;
    settings = {
      cursor.size = 24;
      appearance = {
        # Greeter 1.7.1 always renders named schemes in dark mode.
        # Select Synced with the upstream Noctalia light palette pinned here.
        scheme = "Synced";
        theme_mode = "light";
        palette = {
          primary = "#5d65f5";
          on_primary = "#dadcff";
          secondary = "#8E93D8";
          on_secondary = "#dadcff";
          tertiary = "#0e0e43";
          on_tertiary = "#fef29a";
          error = "#FD4663";
          on_error = "#0e0e43";
          surface = "#e6e8fa";
          on_surface = "#0e0e43";
          surface_variant = "#eff0ff";
          on_surface_variant = "#4b55c8";
          outline = "#8288fc";
          shadow = "#f3edf7";
          hover = "#0e0e43";
          on_hover = "#fef29a";
        };
        wallpaper = {
          fill_mode = "crop";
          # Same JPEG as the desktop, readable by greetd before login.
          path = "${pkgs.fetchurl {
            url = "https://w.wallhaven.cc/full/r7/wallhaven-r7wlqw.jpg";
            hash = "sha256-otH8c7IB9xJyWnwP7w2gGEKPQkDBHQJf5LiuhEhd8b4=";
          }}";
        };
      };
    };
  };

  # Merged with hardware-configuration.nix's subvol=@* options.
  fileSystems."/".options = [
    "compress-force=zstd:1"
    "noatime"
  ];
  fileSystems."/nix".options = [
    "compress-force=zstd:1"
    "noatime"
  ];
  fileSystems."/var/log".options = [
    "compress-force=zstd:1"
    "noatime"
  ];
  fileSystems."/home".options = [
    "compress-force=zstd:1"
    "noatime"
  ];

  console.keyMap = "uk";
  services.xserver.xkb.layout = "gb";

  time.timeZone = "Europe/London";
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.hadijatrojer = {
    isNormalUser = true;
    uid = 1000;
    shell = pkgs.zsh;
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
    ];
  };

  # Set once at initial install; never bump on upgrades.
  system.stateVersion = "26.11";
}
