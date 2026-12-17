{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
  swaywardPkg = inputs.swayward.packages.${system}.default;
  greeterSource = inputs.noctalia-greeter;
  greeterVersion = builtins.head (
    builtins.match ".*version: '([^']+)'.*" (builtins.readFile "${greeterSource}/meson.build")
  );
  sessionData = "${config.services.displayManager.sessionData.desktops}/share";
  greeter = config.services.displayManager.noctalia-greeter;
  euroOffice = pkgs.euro-office-desktopeditors.override {
    stdenv = pkgs.stdenv // {
      mkDerivation =
        args:
        (pkgs.stdenv.mkDerivation args).overrideAttrs (old: {
          # Let Euro-Office choose native Wayland or X11 for the current session.
          preFixup = lib.replaceStrings [ ''--set QT_QPA_PLATFORM "xcb"'' ] [ "" ] old.preFixup;
        });
    };
  };
  # NixOS systemd.user.services resets PATH to a minimal store-only path unless
  # overridden; scripts under sway/ need ~/.local/bin + system sw.
  userPath = lib.mkForce "%h/.local/bin:/run/wrappers/bin:/run/current-system/sw/bin";
in
{
  # Catppuccin Mocha 16-color Linux VT palette + HiDPI Terminus font for the virtual consoles.
  console = {
    earlySetup = true;
    font = "${pkgs.terminus_font}/share/consolefonts/ter-v32n.psf.gz";
    packages = [ pkgs.terminus_font ];
    colors = [
      "1e1e2e"
      "f38ba8"
      "2e6f40"
      "f9e2af"
      "89b4fa"
      "cba6f7"
      "94e2d5"
      "bac2de"
      "585b70"
      "f38ba8"
      "a6e3a1"
      "f9e2af"
      "89b4fa"
      "cba6f7"
      "94e2d5"
      "cdd6f4"
    ];
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    package = pkgs.noctalia-greeter.overrideAttrs {
      version = greeterVersion;
      src = greeterSource;
    };
    settings.keyboard.layout = "gb";
  };

  # Let the greeter discover sessions registered by NixOS display-manager modules.
  services.greetd.settings.default_session.command = lib.concatStringsSep " " [
    "${pkgs.coreutils}/bin/env"
    "XDG_DATA_DIRS=${sessionData}"
    (lib.getExe' greeter.package "noctalia-greeter-session")
    (lib.escapeShellArgs greeter.extraArgs)
  ];

  security.pam.services.noctalia = { };

  # Register both compositor sessions.
  programs.sway.enable = true;
  services.displayManager.sessionPackages = [ swaywardPkg ];

  security.pam.services.swaylock = { };

  # Audio & desktop portals
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config = {
      common.default = [ "gtk" ];
      sway = {
        default = [ "gtk" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "wlr" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "wlr" ];
      };
      swayward = {
        default = [ "gtk" ];
        # Swayward provides the Mutter interfaces used by GNOME screen capture.
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
      };
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
      xdg-desktop-portal-gtk
    ];
  };

  # Linux-only fonts (shared Nerd Fonts live in modules/fonts.nix).
  fonts.packages = with pkgs; [
    font-awesome
    inter
    noto-fonts-color-emoji
  ];

  environment.sessionVariables = {
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
  };

  environment.systemPackages = with pkgs; [
    adwaita-icon-theme
    # Compositor / session stack
    swaywardPkg
    swaylock
    inputs.luciole.packages.${system}.default
    noctalia
    foot
    google-chrome
    (zoom-us.override { wlrXdgDesktopPortalSupport = true; })
    cider-2
    vscode
    euroOffice
    chatgpt
    satty
    wl-clipboard
    grim
    slurp
    wayfreeze
    brightnessctl
    playerctl
    jq
    xwayland-satellite
    libnotify
    wlr-randr
    xdg-terminal-exec
    xdg-user-dirs
  ];

  xdg.mime.defaultApplications = lib.genAttrs [
    "application/msword"
    "application/vnd.ms-excel"
    "application/vnd.ms-powerpoint"
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
    "application/vnd.openxmlformats-officedocument.presentationml.presentation"
  ] (_: "euro-office-euro-office.desktop");

  systemd.user.targets.sway-session.wants = [
    "noctalia.service"
    "cider-watchdog.timer"
  ];
  systemd.user.timers.cider-watchdog = {
    description = "Check for runaway Cider processes";
    partOf = [ "sway-session.target" ];
    timerConfig = {
      OnActiveSec = "3min";
      OnUnitActiveSec = "2min";
      AccuracySec = "15s";
    };
  };
  systemd.user.services.cider-watchdog = {
    description = "Stop runaway Cider while the desktop is locked";
    path = [
      pkgs.coreutils
      pkgs.systemd
      pkgs.glibc.bin
    ];
    unitConfig.ConditionFileIsExecutable = "%h/dotfiles/scripts/cider-watchdog";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/bash %h/dotfiles/scripts/cider-watchdog";
    };
  };
  systemd.user.services.noctalia = {
    description = "Noctalia Desktop Shell";
    partOf = [ "sway-session.target" ];
    environment.PATH = userPath;
    serviceConfig = {
      ExecStart = "${pkgs.noctalia}/bin/noctalia";
      Restart = "on-failure";
      RestartSec = 2;
    };
  };
}
