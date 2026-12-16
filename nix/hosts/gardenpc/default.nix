{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  rexRelease = builtins.fromJSON (builtins.readFile inputs.rex-release);
  rexArtifact = lib.findFirst (
    artifact: artifact.filename == "rex-linux-amd64.tar.gz"
  ) (throw "Rex stable release has no Linux amd64 archive") rexRelease.artifacts;
  rex = pkgs.stdenvNoCC.mkDerivation {
    pname = "rex-server";
    inherit (rexRelease) version;
    src = pkgs.fetchurl {
      url = rexArtifact.downloadUrl;
      inherit (rexArtifact) sha256;
    };
    sourceRoot = ".";
    nativeBuildInputs = [ pkgs.autoPatchelfHook ];
    dontConfigure = true;
    dontBuild = true;
    installPhase = ''
      runHook preInstall
      install -Dm755 rex "$out/bin/rex"
      ln -s rex "$out/bin/rex-open"
      runHook postInstall
    '';
  };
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

  environment.systemPackages = [ rex ];

  services.tailscale.extraSetFlags = [ "--operator=hadijatrojer" ];
  # Apply operator changes on switch even when tailscaled is already running.
  systemd.services.tailscaled-set.wantedBy = [ "multi-user.target" ];

  systemd.user.services = lib.mapAttrs mountService mounts // {
    t3code = {
      description = "T3 Code server";
      wantedBy = [ "default.target" ];
      # Leave active agent sessions running across system upgrades.
      restartIfChanged = false;
      unitConfig.ConditionUser = "hadijatrojer";
      environment = {
        PATH = lib.mkForce "%h/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin";
        T3CODE_HOME = "%h/.t3";
      };
      serviceConfig = {
        WorkingDirectory = "%h";
        EnvironmentFile = "-%h/.t3/service.env";
        ExecStart = "/run/current-system/sw/bin/t3 serve --host 127.0.0.1 --port 3773 --tailscale-serve";
        KillMode = "mixed";
        OOMPolicy = "continue";
        Restart = "always";
        RestartSec = "5s";
        CPUWeight = 1000;
        IOWeight = 1000;
        MemoryLow = "1536M";
        OOMScoreAdjust = 100;
      };
    };
    rex = {
      description = "Rex personal server";
      requires = [ "rex.socket" ];
      after = [ "rex.socket" ];
      restartIfChanged = false;
      environment = {
        GODEBUG = "";
        REX_CGROUP_DELEGATED = "1";
        PATH = lib.mkForce "%h/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin";
      };
      serviceConfig = {
        Type = "notify";
        ExecStartPre = "${pkgs.coreutils}/bin/rm -f %t/rex/login-server.sock";
        ExecStart = "${rex}/bin/rex server run --log-format text";
        ExecStopPost = "${pkgs.coreutils}/bin/rm -f %t/rex/login-server.sock";
        Restart = "on-failure";
        RestartSec = "5s";
        KillMode = "mixed";
        OOMPolicy = "continue";
        OOMScoreAdjust = 0;
        Delegate = true;
        DelegateSubgroup = "server";
      };
    };
    sensor-logger = {
      description = "Log sensor readings to SQLite";
      path = [
        pkgs.lm_sensors
        pkgs.libnotify
      ];
      unitConfig.ConditionPathExists = "%h/dotfiles/scripts/sensor-logger.py";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe pkgs.python3} %h/dotfiles/scripts/sensor-logger.py";
        Nice = 10;
      };
    };
  };

  systemd.user.sockets.rex = {
    description = "Rex personal server socket";
    wantedBy = [ "sockets.target" ];
    socketConfig = {
      ListenStream = "%t/rex/server.sock";
      SocketMode = "0600";
      DirectoryMode = "0700";
      RemoveOnStop = true;
    };
  };

  systemd.user.timers.sensor-logger = {
    description = "Periodically log sensor readings to SQLite";
    wantedBy = [ "timers.target" ];
    unitConfig.ConditionUser = "hadijatrojer";
    timerConfig = {
      OnStartupSec = "2min";
      OnUnitActiveSec = "5min";
      AccuracySec = "30s";
    };
  };

  services.displayManager.noctalia-greeter = {
    cursorTheme.package = pkgs.adwaita-icon-theme;
    settings = {
      cursor.size = 24;
      idle.timeout = 300;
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
    linger = true;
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
