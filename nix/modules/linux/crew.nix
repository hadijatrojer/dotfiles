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
      mu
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
      pkgs.gnugrep
      pkgs.systemd
    ];
    # The pinned script negates the command before capturing its status.
    text = builtins.replaceStrings [ ''if ! "$@"; then'' ] [ ''if "$@"; then return 0; else'' ] (
      builtins.readFile "${inputs.mu-crew-dotfiles}/scripts/crew-init"
    );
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
