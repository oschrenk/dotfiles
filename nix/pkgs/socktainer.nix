{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation rec {
  pname = "socktainer";
  version = "1.6.1";

  src = fetchurl {
    url = "https://github.com/socktainer/socktainer/releases/download/v${version}/socktainer.zip";
    hash = "sha256-lpEVsR1Flkz5biwp1E0hXrcpo/1ZHxPzXbBk3+esMj8=";
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";

  # keep the Developer ID signature intact
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 socktainer $out/bin/socktainer
    runHook postInstall
  '';

  meta = {
    description = "Docker-compatible API on top of Apple container";
    homepage = "https://github.com/socktainer/socktainer";
    license = lib.licenses.asl20;
    mainProgram = "socktainer";
    platforms = [ "aarch64-darwin" ];
  };
}
