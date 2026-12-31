{
  imports = [
    ./claude.nix
    ./herdr.nix
    ./mcp.nix
    ./omp.nix
  ];

  sops.secrets.grafana-service-account-token = { };
}
