{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation rec {
  pname = "atuin";
  version = "18.25.1";

  src = fetchurl {
    url = "https://github.com/atuinsh/atuin/releases/download/v${version}/atuin-aarch64-apple-darwin.tar.gz";
    hash = "sha256-wtlK502lXGRN4Izj7tsKvV9KMjQPPpuOLa3il2SsUkw=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm755 atuin $out/bin/atuin
    runHook postInstall
  '';

  meta = {
    description = "Replacement for a shell history which records additional commands context";
    homepage = "https://github.com/atuinsh/atuin";
    license = lib.licenses.mit;
    mainProgram = "atuin";
    platforms = [ "aarch64-darwin" ];
  };
}
