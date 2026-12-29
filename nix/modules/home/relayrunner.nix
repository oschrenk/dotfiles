# RelayRunner: takes GitHub Actions jobs from private repos on this Mac. The
# machine token lives in ~/.relayrunner/; sign-in is a one-time browser approval.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.relayrunner;
  log = "${config.home.homeDirectory}/Library/Logs/relayrunner.log";
in
{
  options.my.relayrunner.enable = lib.mkEnableOption "a launchd-supervised `relayrunner connect`";

  config = lib.mkIf cfg.enable {
    home.packages = [ pkgs.relayrunner ];

    # Without --events, connect never reads stdin, so launchd's /dev/null keeps it online.
    launchd.agents.relayrunner = {
      enable = true;
      config = {
        ProgramArguments = [
          (lib.getExe pkgs.relayrunner)
          "connect"
          "--isolated"
          "--macos"
        ];
        # Determinate's nix, so install-nix-action finds it and skips installing.
        EnvironmentVariables.PATH = "/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
        RunAtLoad = true;
        KeepAlive = true;
        ProcessType = "Background";
        StandardOutPath = log;
        StandardErrorPath = log;
      };
    };
  };
}
