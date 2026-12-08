{
  stdenv,
  callPackage,
  common ? callPackage ./common.nix { },
}:
let
  pname = "sparkyfitness-frontend";

  pnpmWorkspaces = [
    "sparkyfitnessfrontend"
    "@workspace/shared"
  ];

  pnpmHash = "sha256-lLzv5cuK+bbha4ECxfoD8ry728a55lyV0u4AjZJ9xU0=";
in
stdenv.mkDerivation (finalAttrs: {
  inherit pname;
  inherit (common) version src;
  inherit pnpmWorkspaces;

  pnpmDeps = common.fetchPnpmDeps' {
    inherit (finalAttrs)
      pname
      version
      src
      pnpmWorkspaces
      ;
    fetcherVersion = 3;
    hash = pnpmHash;
  };

  nativeBuildInputs = [
    common.nodejs
    common.pnpm
    common.pnpmConfigHook'
  ];

  buildPhase = ''
    runHook preBuild
    pnpm --filter sparkyfitnessfrontend exec vite build
    runHook postBuild
  '';

  doCheck = true;
  checkPhase = ''
    runHook preCheck
    NODE_OPTIONS="--max-old-space-size=4096" pnpm --filter sparkyfitnessfrontend run validate
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    cp -r SparkyFitnessFrontend/dist "$out"
    runHook postInstall
  '';

  passthru.updateScript = common.updateScript;

  meta = common.meta // {
    description = "SparkyFitness web frontend (static build)";
  };
})
