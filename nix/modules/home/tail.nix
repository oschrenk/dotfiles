{ config, osConfig, ... }:
{
  home.file.".config/tail/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${osConfig.my.host.dotfiles}/config/tail/config.toml";
}
