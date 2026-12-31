{ inputs, ... }:
{
  imports = [ inputs.self.homeManagerModules.omp ];

  programs.omp = {
    enable = true;
    mcp.enable = true;
  };
}
