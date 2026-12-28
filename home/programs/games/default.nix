{ pkgs, self, ... }:
{
  imports = [
    ./mangohud.nix
    ./osu.nix
  ];

  home.packages =
    with pkgs;
    [
      epic-games-launcher
      winetricks
      adwsteamgtk
      steam-run
      oversteer
      shadps4
      # cemu
      eden
      ryubing
      dolphin-emu
      leshade
    ]
    ++ (
      let
        p = self.packages.${pkgs.stdenv.hostPlatform.system};
      in
      [
        p.bbport
        p.lichii
        p.longshot-launcher
        p.playdb-cnt
      ]
    );
}
