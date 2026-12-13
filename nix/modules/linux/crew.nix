{
  inputs,
  pkgs,
  pkgs-unstable,
  ...
}:

let
  system = pkgs.stdenv.hostPlatform.system;
  crewPackages = map (input: input.packages.${system}.default) (
    with inputs;
    [
      mu3
      mule
      murmur
      museum
      muzzle
    ]
  );
  crewInit = pkgs.writeShellApplication {
    name = "crew-init";
    runtimeInputs = crewPackages ++ [
      pkgs-unstable.pi-coding-agent
      pkgs.coreutils
      pkgs.systemd
    ];
    text = ''
      failed=0
      step() {
        "$@" || {
          echo "crew-init: $* failed (exit $?)" >&2
          failed=1
        }
      }

      step murmur init
      step mu3 init
      step muzzle init
      if [ -f "''${MUSEUM_CONFIG:-$HOME/.config/museum/config.toml}" ]; then
        step museum init --no-sync
      fi
      step mule init

      share=/run/current-system/sw/share/pi
      for tool in mule muzzle museum; do
        if [ -d "$share/$tool" ]; then
          step pi install "$share/$tool"
        fi
      done

      exit "$failed"
    '';
  };
in
{
  environment.systemPackages = crewPackages ++ [ crewInit ];
  environment.pathsToLink = [ "/share/pi" ];

  systemd.user.services.crew-init = {
    description = "Initialize mu-crew tools and register Pi extensions";
    wantedBy = [ "default.target" ];
    unitConfig.ConditionUser = "hadijatrojer";
    restartTriggers = [ crewInit ];
    path = [ "/run/current-system/sw" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${crewInit}/bin/crew-init";
    };
  };
}
