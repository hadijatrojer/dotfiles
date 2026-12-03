{ pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "gardenpc";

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
    "compress=zstd:1"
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
