{
  pkgs,
  config,
  lib,
  ...
}:
{
  services.gpg-agent = {
    enable = true;
    enableZshIntegration = config.programs.zsh.enable;
    enableSshSupport = true;
    enableScDaemon = true;
    pinentry.package = lib.mkDefault (
      if pkgs.stdenv.hostPlatform.isDarwin then pkgs.pinentry_mac else pkgs.pinentry-gnome3
    );
  };

  services.ssh-agent.enable = false;

  programs.gpg.enable = true;
}
