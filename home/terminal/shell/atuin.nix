{ config, pkgs, ... }:
{
  programs.atuin = {
    enable = true;
    daemon.enable = !pkgs.stdenv.hostPlatform.isDarwin;

    enableZshIntegration = config.programs.zsh.enable;
  };
}
