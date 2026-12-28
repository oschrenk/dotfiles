{
  lib,
  writeShellApplication,
  hc,
}:

writeShellApplication {
  name = "hc";
  text = ''
    token="$(<"$HOME/.config/hc/token")"
    export HARDCOVER_API_KEY="Bearer ''${token#Bearer }"
    exec ${lib.getExe hc} "$@"
  '';
}
