{
  inputs,
  ...
}:
{
  imports = [
    inputs.nvf.homeModules.default
    ./settings.nix
  ];

  programs.nvf = {
    enable = true;
    enableManpages = true;
  };
}
