# RelayRunner macOS jobs run unsandboxed on the host, so they run as their own
# user. Its own group keeps it out of `staff`, which may enter /Users/oliver.
{ lib, pkgs, ... }:
let
  user = "relay-macos";
  group = "relay";
  id = 502;
  home = "/Users/${user}";
  machineName = "maxbook-relayrunner-macos";
  logDir = "${home}/Library/Logs";
  log = "${logDir}/relayrunner.log";
in
{
  users = {
    knownGroups = [ group ];
    groups.${group} = {
      gid = id;
      description = "RelayRunner";
    };

    knownUsers = [ user ];
    users.${user} = {
      uid = id;
      gid = id;
      inherit home;
      createHome = true;
      isHidden = true;
      description = "RelayRunner macOS jobs";
    };
  };

  system.activationScripts.users.text = lib.mkAfter ''
    install -d -m 700 -o ${user} -g ${group} ${home}/Library ${logDir}
  '';

  # Sign-in prints its URL and code to the log; the token stays in ~/.relayrunner.
  launchd.daemons.relayrunner.serviceConfig = {
    UserName = user;
    GroupName = group;
    ProgramArguments = [
      (lib.getExe pkgs.relayrunner)
      "connect"
      "--no-isolated"
      "--name"
      machineName
    ];
    # The runner passes only these to job steps; Nix first, so install-nix-action skips.
    EnvironmentVariables = {
      HOME = home;
      USER = user;
      LOGNAME = user;
      PATH = "/nix/var/nix/profiles/default/bin:/run/current-system/sw/bin:/usr/bin:/bin:/usr/sbin:/sbin";
    };
    WorkingDirectory = home;
    RunAtLoad = true;
    KeepAlive = true;
    ProcessType = "Background";
    StandardOutPath = log;
    StandardErrorPath = log;
  };
}
