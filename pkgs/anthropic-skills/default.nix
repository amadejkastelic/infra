{
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
  ...
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "anthropic-skills";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "6e83444ffacecd38b93d1be8381967de84a427f6";
    hash = "sha256-px3KMfWa5pJ5FhlQPANn7wN17Fk5kKzk/SjuBwoU7iU=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    cp -r . $out
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--flake"
      "--version=branch"
    ];
  };

  meta.description = "Anthropic's official Claude skills repository";
})
