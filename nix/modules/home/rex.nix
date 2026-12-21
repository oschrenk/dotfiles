{
  config,
  lib,
  osConfig,
  ...
}:
let
  rexCliDir = "${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS";
in
{
  home = {
    sessionPath = [ rexCliDir ];

    file.".config/rex".source =
      config.lib.file.mkOutOfStoreSymlink "${osConfig.my.host.dotfiles}/config/rex";

    # CustomUserPreferences cannot write data values.
    activation.rexCustomThemes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      run /usr/bin/defaults write com.superlogical.rex Workspace.customThemes \
        -data "$(/usr/bin/xxd -p ${../../../config/rex/custom-themes.json} | tr -d '\n')"
    '';
  };
}
