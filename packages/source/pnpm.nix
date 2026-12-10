{
  fetchurl,
  lib,
  nodejs-slim,
  stdenvNoCC,
  release,
}:
let
  system = stdenvNoCC.hostPlatform.system;
  artifact =
    release.pnpm.${system}
      or (throw "T3 Code ${release.version} has no pinned pnpm ${release.pnpmVersion} artifact for ${system}");
in
stdenvNoCC.mkDerivation {
  pname = "pnpm";
  version = release.pnpmVersion;
  src = fetchurl {
    inherit (artifact) url hash;
  };
  sourceRoot = ".";
  dontBuild = true;
  dontPatchELF = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/libexec/pnpm" "$out/bin"
    cp -r pnpm dist "$out/libexec/pnpm/"
    chmod 755 "$out/libexec/pnpm/pnpm"
    ln -s "$out/libexec/pnpm/pnpm" "$out/bin/pnpm"

    runHook postInstall
  '';

  passthru = {
    majorVersion = lib.versions.major release.pnpmVersion;
    inherit nodejs-slim;
  };

  meta = {
    description = "Fast, disk space efficient package manager for JavaScript";
    homepage = "https://pnpm.io/";
    changelog = "https://github.com/pnpm/pnpm/releases/tag/v${release.pnpmVersion}";
    license = lib.licenses.mit;
    mainProgram = "pnpm";
    platforms = builtins.attrNames release.pnpm;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
