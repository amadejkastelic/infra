{
  lib,
  buildHomeAssistantComponent,
  fetchFromGitHub,
  nix-update-script,
}:
buildHomeAssistantComponent (finalAttrs: {
  owner = "MarZab";
  domain = "mojelektro_stats";
  version = "1.3.0";

  src = fetchFromGitHub {
    owner = finalAttrs.owner;
    repo = "mojelektro-stats";
    tag = "v${finalAttrs.version}";
    hash = "sha256-S+jHGvFaQeaXr3ThY23NN/Gx6erWBru2TJzfVvwq3kk=";
  };

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--override-filename"
      "pkgs/homeassistant-mojelektro-stats/default.nix"
    ];
  };

  meta = {
    description = "Home Assistant integration importing Moj Elektro electricity data into long-term statistics";
    homepage = "https://github.com/MarZab/mojelektro-stats";
    license = lib.licenses.mit;
  };
})
