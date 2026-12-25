{ config, ... }:

{
  imports = [
    ../modules/darwin/brew/base.nix
    ../modules/darwin/brew/fonts.nix
    ../modules/darwin/brew/gui.nix
    ../modules/darwin/brew/work.nix
  ];

  # PAM / Touch ID for sudo (survives macOS upgrades via sudo_local)
  # See: https://github.com/nix-darwin/nix-darwin/pull/1344
  security.pam.services.sudo_local.touchIdAuth = true;
  security.pam.services.sudo_local.reattach = true;

  # AirBook-specific configuration

  # Apple Silicon — use x86_64-darwin for Intel Macs
  nixpkgs.hostPlatform = "aarch64-darwin";

  system = {
    # Primary user for user-scoped defaults (e.g. Finder, NSGlobalDomain)
    primaryUser = config.my.personal.username;

    # Set once to the nix-darwin version used when first applying.
    # Never change this — it tells nix-darwin how to handle state migrations.
    # Check current version with: nix run nix-darwin -- --version
    # Or see: https://github.com/nix-darwin/nix-darwin/blob/master/CHANGELOG.md
    stateVersion = 6;

    # Reload the prefs database into the running session so system.defaults and
    # CustomUserPreferences apply on darwin-rebuild without a logout. The -u flag
    # means user-level. Undocumented private-framework binary, so behavior may
    # change between macOS releases. Some prefs still need a killall (Dock,
    # Finder, SystemUIServer, cfprefsd) or app restart to pick up plist changes.
    #
    # nix-darwin removed postUserActivation (all activation now runs as root), so
    # we run via `sudo -u $USER` to reach the user's cfprefsd from a root script.
    activationScripts.postActivation.text = ''
      sudo -u ${config.my.personal.username} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
    '';
  };

  home-manager.users.${config.my.personal.username} =
    { config, osConfig, ... }:
    let
      rexBin = "${config.home.homeDirectory}/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS";
      maxbookRex = "olivers-maxbook-rex.${osConfig.my.tailnet.domain}";
      maxbookSplash = "https://olivers-maxbook.${osConfig.my.tailnet.domain}/v1";
      splashModel = "unsloth/Qwen4-35B-A3B-GGUF";
      splashContext = 102400;
      splashOutput = 32000;
    in
    {
      programs.opencode = {
        enable = true;
        settings = {
          model = "maxbook/${splashModel}";
          provider.maxbook = {
            npm = "@ai-sdk/openai-compatible";
            name = "MaxBook splash";
            options.baseURL = maxbookSplash;
            models.${splashModel} = {
              name = "Qwen4 35B A3B";
              limit = {
                context = splashContext;
                output = splashOutput;
              };
            };
          };
        };
        cli.theme = {
          name = "system";
          mode = "system";
        };
      };

      # The personal Gmail archive lives here; msgvault.nix has the schedule.
      my.msgvault.scheduler.enable = true;

      launchd.agents.rex-forward-agent = {
        enable = true;
        config = {
          ProgramArguments = [
            "${rexBin}/rex"
            "-S"
            maxbookRex
            "--autostart=false"
            "do"
            "${config.home.homeDirectory}/.config/rex/forward-agent.lua"
            "--all"
          ];
          EnvironmentVariables = {
            PATH = "${rexBin}:/usr/bin:/bin";
            REX_FORWARD_SERVER = maxbookRex;
          };
          RunAtLoad = true;
          KeepAlive = true;
          StandardOutPath = "${config.home.homeDirectory}/Library/Logs/rex-forward-agent.log";
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/rex-forward-agent.log";
        };
      };
    };

  # AirBook-specific apps go here.
  homebrew.casks = [
    "affinity" # design (v3, free)
    "artisan" # coffee roaster scope
    "docker-desktop" # container runtime; the MaxBook uses apple container
    "openvpn-connect" # work vpn; the MaxBook uses the openvpn daemon instead
    "tailscale-app" # vpn, mesh network
  ];

  # homebrew.masApps = { };
}
