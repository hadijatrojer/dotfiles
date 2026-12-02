{ pkgs, ... }:

{
  # AMD 64-bit + 32-bit Mesa & VAAPI (H264/HEVC/AV1) out of the box.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
}
