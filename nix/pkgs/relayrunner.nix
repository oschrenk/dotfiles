{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  version = "0.45.0";
  # npm's `relayrunner` is a JS shim around this per-platform package, which
  # holds the Rust binary; GitHub releases carry no CLI assets.
  sources = {
    aarch64-darwin = {
      url = "https://registry.npmjs.org/@relayrunner/cli-darwin-arm64/-/cli-darwin-arm64-${version}.tgz";
      hash = "sha256-sXUgJG+neRNKnT45ItxPDJ8T+yrYkpws8E4YV0NmsPI=";
    };
  };
  source =
    sources.${stdenvNoCC.hostPlatform.system}
      or (throw "relayrunner: no prebuilt binary for ${stdenvNoCC.hostPlatform.system}");
in
stdenvNoCC.mkDerivation {
  pname = "relayrunner";
  inherit version;

  src = fetchurl source;

  installPhase = ''
    runHook preInstall
    install -Dm755 relayrunner $out/bin/relayrunner
    runHook postInstall
  '';

  meta = {
    description = "Run GitHub Actions jobs on your machine through the RelayRunner gateway";
    homepage = "https://relayrunner.dev/";
    license = lib.licenses.asl20;
    mainProgram = "relayrunner";
    platforms = lib.attrNames sources;
  };
}
