{
  config,
  lib,
  secretspec,
  ...
}:

let
  secrets = secretspec.lib.read ../../../secretspec.toml;

  cfg = config.services.onepassword-secrets;

  # opnix only sets owner/group/mode on the secret file, never on its parent.
  # Its launchd daemon runs as root and MkdirAll's that parent, so whether the
  # directory ends up root- or user-owned is a race against home-manager's
  # linkGeneration — and the winner sticks, which makes it look machine-specific.
  # extraActivation runs before both the launchd and postActivation (home-manager)
  # phases, so creating the directories here decides it up front.
  secretDirs = lib.unique (
    lib.mapAttrsToList (_: secret: {
      dir = builtins.dirOf secret.path;
      inherit (secret) owner group;
    }) (lib.filterAttrs (_: secret: lib.hasPrefix "/Users/" secret.path) cfg.secrets)
  );
in

{
  system.activationScripts.extraActivation.text = lib.concatMapStringsSep "\n" (d: ''
    mkdir -p '${d.dir}'
    chown ${d.owner}:${d.group} '${d.dir}'
  '') secretDirs;

  # Upstream respawns every 10s on failure; each respawn spends 1Password's
  # pooled request budget. Run once per boot/activation instead.
  launchd.daemons.opnix-secrets.serviceConfig.KeepAlive = lib.mkForce false;

  services.onepassword-secrets = {
    enable = true;
    tokenFile = "/etc/opnix-token";

    secrets = {
      # The atuin daemon is a launchd agent and cannot answer a biometric prompt.
      atuinKey = {
        reference = secrets.ref "ATUIN_SYNC_KEY";
        path = "/Users/${config.system.primaryUser}/.local/share/atuin/key";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      cottageIdentity = {
        reference = secrets.ref "COTTAGE_IDENTITY";
        path = "/Users/${config.system.primaryUser}/.config/cottage/identity";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      ghClaudeToken = {
        reference = secrets.ref "GITHUB_TOKEN_CLAUDE";
        path = "/Users/${config.system.primaryUser}/.config/gh/claude-token";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      gitwatchNtfyUrl = {
        reference = secrets.ref "GITWATCH_NTFY_URL";
        path = "/Users/${config.system.primaryUser}/.config/gitwatch/ntfy-url";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      hardcoverToken = {
        reference = secrets.ref "HARDCOVER_API_KEY";
        path = "/Users/${config.system.primaryUser}/.config/hc/token";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      infuseDeployKey = {
        reference = secrets.ref "INFUSE_DEPLOY_KEY";
        path = "/Users/${config.system.primaryUser}/.ssh/gitwatch_infuse_ed25519";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      infuseDeployKeyPub = {
        reference = secrets.ref "INFUSE_DEPLOY_KEY_PUB";
        path = "/Users/${config.system.primaryUser}/.ssh/gitwatch_infuse_ed25519.pub";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0444";
      };

      # A file, not the login Keychain, which refuses reads from an SSH session.
      lificToken = {
        reference = secrets.ref "LIFIC_BEARER_TOKEN";
        path = "/Users/${config.system.primaryUser}/.config/lific/token";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };

      # Full jira config — kept out of this public repo, stored in the Dotfiles
      # vault (the one the opnix service account can read). jira reads it via
      # JIRA_CONFIG_FILE set in the wrapper.
      jiraConfig = {
        reference = secrets.ref "JIRA_CONFIG";
        kind = "file";
        path = "/Users/${config.system.primaryUser}/.config/jira/config.yml";
        owner = config.system.primaryUser;
        group = "staff";
        mode = "0400";
      };
    };
  };
}
