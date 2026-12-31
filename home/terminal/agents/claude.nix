{
  pkgs,
  config,
  lib,
  inputs,
  self,
  ...
}:
{
  home.packages = [ pkgs.sox ];

  programs.claude-code = {
    enable = true;

    package = inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default;

    plugins = {
      code-review = "${
        self.packages.${pkgs.stdenv.hostPlatform.system}.anthropic-plugins-official
      }/plugins/code-review";
      mattpocock-skills = self.packages.${pkgs.stdenv.hostPlatform.system}.mattpocock-skills;
    };

    skills = {
      skill-creator = "${
        self.packages.${pkgs.stdenv.hostPlatform.system}.anthropic-skills
      }/skills/skill-creator";
    };

    lspServers = {
      rust-analyzer = {
        command = lib.getExe pkgs.rust-analyzer;
        extensionToLanguage.".rs" = "rust";
      };
      gopls = {
        command = lib.getExe pkgs.gopls;
        extensionToLanguage.".go" = "go";
      };
      nixd = {
        command = lib.getExe pkgs.nixd;
        extensionToLanguage.".nix" = "nix";
      };
      starpls = {
        command = lib.getExe pkgs.starpls;
        extensionToLanguage = {
          ".bzl" = "starlark";
          ".star" = "starlark";
          ".bazel" = "starlark";
        };
      };
    };

    mcpServers = config.programs.mcp.servers;

    settings = {
      includeCoAuthoredBy = false;
      enableAllProjectMcpServers = true;
      showClearContextOnPlanAccept = true;
      outputStyle = "concise";
      tui = "default";

      voice = {
        enabled = true;
        mode = "hold";
      };

      env = {
        CLAUDE_CODE_AUTO_MODE_SERVER = "0";
        CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
        CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS = "1";
        API_TIMEOUT_MS = "3000000";
      };
    };
  };
}
