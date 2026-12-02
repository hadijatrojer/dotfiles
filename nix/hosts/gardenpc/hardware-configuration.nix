# Replace with nixos-generate-config output from the mounted target disk.
{ lib, ... }:

{
  assertions = [
    {
      assertion = false;
      message = "Generate gardenpc's hardware-configuration.nix on the target disk before building the installed system.";
    }
  ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
