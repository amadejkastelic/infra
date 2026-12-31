{ config, ... }:
{
  programs.carapace = {
    enable = true;

    enableZshIntegration = config.programs.zsh.enable;
  };
}
