{ pkgs, lib, ... }:
{
  programs.mpv = {
    enable = true;
    defaultProfiles = [ "gpu-hq" ];
    scripts = lib.optionals (!pkgs.stdenv.hostPlatform.isDarwin) [ pkgs.mpvScripts.mpris ];
    config = lib.optionalAttrs (!pkgs.stdenv.hostPlatform.isDarwin) {
      target-colorspace-hint-mode = "source";
    };
  };
}
