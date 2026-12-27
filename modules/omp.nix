{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkIf mkOption types;

  cfg = config.programs.omp;

  yamlFormat = pkgs.formats.yaml { };
  jsonFormat = pkgs.formats.json { };

  agentDir = "${config.home.homeDirectory}/.omp/agent";

  optional =
    type: description:
    mkOption {
      type = types.nullOr type;
      default = null;
      inherit description;
    };

  stripNulls =
    value:
    if lib.isAttrs value then
      lib.filterAttrs (_: item: item != null) (lib.mapAttrs (_: stripNulls) value)
    else if lib.isList value then
      map stripNulls value
    else
      value;

  price =
    description:
    mkOption {
      type = types.number;
      default = 0;
      description = "${description} Defaults to 0.";
    };

  costType = types.submodule {
    options = {
      input = price "Price per million input tokens.";
      output = price "Price per million output tokens.";
      cacheRead = price "Price per million cached input tokens.";
      cacheWrite = price "Price per million cache write tokens.";
    };
  };

  modelType = types.submodule {
    freeformType = yamlFormat.type;
    options = {
      id = mkOption {
        type = types.str;
        description = "Model id sent to the provider.";
      };
      name = optional types.str "Display name. Defaults to the id.";
      api = optional types.str "Transport API. Defaults to the provider's api.";
      baseUrl = optional types.str "Endpoint. Defaults to the provider's baseUrl.";
      reasoning = optional types.bool "Whether the model supports thinking.";
      input = optional (types.listOf types.str) "Input modalities such as text and image.";
      contextWindow = optional types.ints.positive "Prompt context window in tokens.";
      maxContextWindow = optional types.ints.positive "Larger window accepted by the provider.";
      maxTokens = optional types.ints.positive "Maximum output tokens.";
      cost = optional costType "Price per million tokens.";
      headers = optional (types.attrsOf types.str) "Extra request headers for this model.";
    };
  };

  providerType = types.submodule {
    freeformType = yamlFormat.type;
    options = {
      baseUrl = optional types.str "API base URL.";
      api = optional types.str "Transport API such as anthropic-messages or openai-completions.";
      apiKey = optional types.str ''
        Environment variable name, literal key, or !command whose trimmed stdout is the key.
      '';
      auth = optional (types.enum [
        "apiKey"
        "none"
        "oauth"
      ]) "Credential style. Defaults to apiKey.";
      headers = optional (types.attrsOf types.str) "Extra request headers sent with every request.";
      authHeader = optional types.bool "Send the resolved key as an Authorization Bearer header.";
      disableStrictTools = optional types.bool "Omit the strict field on tool schemas.";
      models = mkOption {
        type = types.listOf modelType;
        default = [ ];
        description = "Models served by this provider. Leave empty to only override a built-in one.";
      };
    };
  };

  mcpServers = lib.mapAttrs (
    _: server:
    lib.hm.mcp.transformMcpServer {
      inherit server;
      mkFileRef = path: "!${pkgs.coreutils}/bin/cat ${path}";
      extraTransforms = [
        (
          server':
          (removeAttrs server' [ "type" ])
          // {
            type = if server'.url != null then "http" else "stdio";
          }
        )
      ];
    }
  ) config.programs.mcp.servers;

  providerAssertions = lib.concatLists (
    lib.mapAttrsToList (
      name: provider:
      let
        path = "programs.omp.providers.${name}";
      in
      lib.optionals (provider.models != [ ]) [
        {
          assertion = provider.baseUrl != null || lib.all (model: model.baseUrl != null) provider.models;
          message = "${path}: baseUrl is required when models is set.";
        }
        {
          assertion = provider.apiKey != null || (provider.auth != null && provider.auth != "apiKey");
          message = "${path}: apiKey is required unless auth is none or oauth.";
        }
        {
          assertion = provider.api != null || lib.all (model: model.api != null) provider.models;
          message = "${path}: api is required on the provider or on every model.";
        }
      ]
    ) cfg.providers
  );
in
{
  options.programs.omp = {
    enable = lib.mkEnableOption "omp (oh-my-pi)";

    package = lib.mkPackageOption pkgs "omp" { nullable = true; };

    providers = mkOption {
      type = types.attrsOf providerType;
      default = { };
      example = {
        ollama = {
          baseUrl = "http://localhost:11434/v1";
          api = "openai-completions";
          apiKey = "ollama";
          models = [ { id = "llama3.1:8b"; } ];
        };
      };
      description = ''
        Custom providers written to {file}`~/.omp/agent/models.yml`. A
        provider with {option}`models` needs {option}`baseUrl`,
        {option}`apiKey` and an api, on the provider or on every model. A
        provider without models only overrides a built-in one. Fields this
        module does not declare, such as `compat`, `modelOverrides` or
        `discovery`, are passed through as YAML. See
        <https://omp.sh/docs/custom-models> for the full schema.
      '';
    };

    settings = mkOption {
      type = yamlFormat.type;
      default = { };
      example = {
        startup.quiet = true;
        retry.maxRetries = 3;
        modelRoles.default = "ollama/llama3.1:8b";
      };
      description = ''
        Settings merged into {file}`~/.omp/agent/config.yml` on activation.
        Declared values take precedence over what omp or you changed at
        runtime; keys that are not declared are kept. An empty set leaves the
        file to omp. See <https://omp.sh/docs/settings> for the full list of
        options.
      '';
    };

    mcp.enable = lib.mkEnableOption "writing {file}`~/.omp/agent/mcp.json` from {option}`programs.mcp.servers`";
  };

  config = mkIf cfg.enable {
    assertions = [
      {
        assertion = !cfg.mcp.enable || config.programs.mcp.enable;
        message = "programs.omp.mcp.enable requires programs.mcp.enable.";
      }
    ]
    ++ providerAssertions;

    home = {
      packages = mkIf (cfg.package != null) [ cfg.package ];

      activation.ompSettings = mkIf (cfg.settings != { }) (
        lib.hm.dag.entryAfter [ "linkGeneration" ] (
          lib.hm.generators.mkImpureConfigMerger {
            inherit pkgs;
            format = "yaml";
            empty = "{}";
            jqOperation = "$dynamic * $static";
            path = "${agentDir}/config.yml";
            staticSettings = yamlFormat.generate "omp-config.yml" cfg.settings;
            mode = "600";
          }
        )
      );

      file = {
        ".omp/agent/models.yml" = mkIf (cfg.providers != { }) {
          source = yamlFormat.generate "omp-models.yml" {
            providers = stripNulls cfg.providers;
          };
        };

        ".omp/agent/mcp.json" = mkIf (cfg.mcp.enable && config.programs.mcp.servers != { }) {
          source = jsonFormat.generate "omp-mcp.json" { inherit mcpServers; };
        };
      };
    };
  };
}
