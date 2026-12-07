# msgvault — archive email and chat. MSGVAULT_HOME is set to this directory in
# fish.nix, so it holds the database and attachments too. The Google client
# secret and OAuth tokens live in the login Keychain, see docs/msgvault.md.
# Migrated from chezmoi (home/private_dot_config/private_msgvault/).
{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  cfg = config.my.msgvault.scheduler;
  tomlFormat = pkgs.formats.toml { };
  token = "/run/current-system/sw/bin/msgvault-token";
  home = "${config.xdg.configHome}/msgvault";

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
  }
  // lib.optionalAttrs cfg.enable {
    accounts = [
      {
        email = osConfig.my.personal.email;
        inherit (cfg) schedule;
        enabled = true;
      }
    ];
    # launchd owns the daemon: CLI commands must use it, never start or replace
    # their own. Only valid where the agent below runs, hence behind the option.
    server = {
      daemon_auto_start = false;
      daemon_auto_restart = "never";
    };
  };
  configFile = tomlFormat.generate "msgvault-config.toml" settings;
in
{
  options.my.msgvault.scheduler = {
    enable = lib.mkEnableOption "a launchd-supervised `msgvault serve` that syncs the personal Gmail account on a schedule";
    schedule = lib.mkOption {
      type = lib.types.str;
      default = "0 20 * * *";
      description = "Cron schedule for the personal Gmail sync, in local time.";
    };
  };

  config = lib.mkMerge [
    {
      # The single file, never the directory: msgvault.db and attachments/ live
      # alongside it and a directory symlink would swallow them.
      #
      # No secret in here, only the msgvault-token commands and a rate limit, so the
      # world-readable nix store is fine.
      xdg.configFile."msgvault/config.toml".source = configFile;

      # chezmoi's private_ prefix held this at 0700 and home-manager creates
      # parents at 0755. The mail archive lands here, so restore the mode.
      home.activation.msgvaultConfigMode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        [ -d "$HOME/.config/msgvault" ] && chmod 700 "$HOME/.config/msgvault"
      '';
    }

    (lib.mkIf cfg.enable {
      launchd.agents.msgvault = {
        enable = true;
        config = {
          ProgramArguments = [
            "/run/current-system/sw/bin/msgvault"
            "serve"
          ];
          EnvironmentVariables = {
            # Without it msgvault falls back to ~/.msgvault, an empty archive.
            MSGVAULT_HOME = home;
            # Unused by msgvault. Puts the config's hash in this plist, so a
            # config change reloads the agent and serve reads the new schedule.
            MSGVAULT_CONFIG_STORE_PATH = "${configFile}";
          };
          RunAtLoad = true;
          KeepAlive = true;
          ProcessType = "Background";
          StandardOutPath = "${config.home.homeDirectory}/Library/Logs/msgvault.log";
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/msgvault.log";
        };
      };
    })
  ];
}
