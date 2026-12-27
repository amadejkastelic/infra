{
  config,
  pkgs,
  inputs,
  ...
}:
{
  imports = [ inputs.self.homeManagerModules.omp ];

  programs.omp = {
    enable = true;
    mcp.enable = true;

    providers.zai-claude = {
      baseUrl = "https://api.z.ai/api/anthropic";
      api = "anthropic-messages";
      auth = "apiKey";
      apiKey = "!${pkgs.coreutils}/bin/cat ${config.sops.secrets.z-ai-api-token.path}";
      models =
        map
          (id: {
            inherit id;
            reasoning = true;
            input = [
              "text"
              "image"
            ];
            contextWindow = 1000000;
            maxTokens = 131072;
          })
          [
            "glm-5.4"
            "glm-5.3-flash"
          ];
    };
  };
}
