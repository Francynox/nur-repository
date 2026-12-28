{
  lib,
  fetchFromGitHub,
  nodejs_26,
  pnpm_10,
  fetchPnpmDeps,
  pnpmConfigHook,
  writeShellApplication,
  nix-update,
  nix,
}:
let
  version = "1.14.1";

  src = fetchFromGitHub {
    owner = "CodeWithCJ";
    repo = "SparkyFitness";
    rev = "v${version}";
    hash = "sha256-lLdQofjC4amuFzrcY2fTFVlQMOqicpzeKZJ4BsgxZCo=";
  };

  nodejs = nodejs_26;
  pnpm = pnpm_10;

  fetchPnpmDeps' = fetchPnpmDeps.override { inherit pnpm; };
  pnpmConfigHook' = pnpmConfigHook.override { inherit pnpm; };

  updateScript = lib.getExe (writeShellApplication {
    name = "update-sparkyfitness";
    runtimeInputs = [
      nix-update
      nix
    ];
    text = builtins.readFile ./update.sh;
  });
in
{
  inherit
    version
    src
    nodejs
    pnpm
    fetchPnpmDeps'
    pnpmConfigHook'
    updateScript
    ;

  meta = {
    homepage = "https://github.com/CodeWithCJ/SparkyFitness";
    # Upstream LICENSE restricts use to non-commercial purposes only.
    license = lib.licenses.unfree;
    platforms = lib.platforms.linux;
  };
}
