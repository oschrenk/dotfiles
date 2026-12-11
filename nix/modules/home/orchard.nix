{ orchard, pkgs, ... }:

{
  home.packages = [ orchard.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
