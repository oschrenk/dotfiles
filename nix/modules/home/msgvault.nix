# msgvault — archive email and chat. MSGVAULT_HOME is set to this directory in
# fish.nix, so it holds the database and attachments too. The Google client
# secret and OAuth tokens live in the login Keychain, see docs/msgvault.md.
# Migrated from chezmoi (home/private_dot_config/private_msgvault/).
{ lib, pkgs, ... }:
let
  tomlFormat = pkgs.formats.toml { };
  token = "/run/current-system/sw/bin/msgvault-token";

  # Nix settings rather than a static file, so a host can merge in its own keys.
  settings = {
    oauth = {
      client_secrets_command = [
        token
        "client-secret"
      ];
      tokens = {
        read_command = [
          token
          "read"
        ];
        write_command = [
          token
          "write"
        ];
        delete_command = [
          token
          "delete"
        ];
        list_command = [
          token
          "list"
        ];
      };
    };
    sync.rate_limit_qps = 5;
    telemetry.enabled = false;
  };
in
{
  # The single file, never the directory: msgvault.db and attachments/ live
  # alongside it and a directory symlink would swallow them.
  #
  # No secret in here, only the msgvault-token commands and a rate limit, so the
  # world-readable nix store is fine.
  xdg.configFile."msgvault/config.toml".source = tomlFormat.generate "msgvault-config.toml" settings;

  # chezmoi's private_ prefix held this at 0700 and home-manager creates
  # parents at 0755. The mail archive lands here, so restore the mode.
  home.activation.msgvaultConfigMode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    [ -d "$HOME/.config/msgvault" ] && chmod 700 "$HOME/.config/msgvault"
  '';
}
