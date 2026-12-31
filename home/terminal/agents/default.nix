{
  imports = [
    ./claude.nix
    ./herdr.nix
    ./mcp.nix
    ./omp.nix
  ];

  sops.secrets = {
    kimi-api-token = { };
    grafana-service-account-token = { };
  };
}
