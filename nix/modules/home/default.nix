{ username, ... }:

{
  imports = [
    ../darwin/defaults/user/accessibility.nix
    ../darwin/defaults/user/appearance.nix
    ../darwin/defaults/user/desktop.nix
    ../darwin/defaults/user/finder.nix
    ../darwin/defaults/user/keyboard.nix
    ../darwin/defaults/user/keyboard-shortcuts.nix
    ../darwin/defaults/user/menubar.nix
    ../darwin/defaults/user/spotlight.nix
    ./aerospace.nix
    ./arbol.nix
    ./arto.nix
    ./atuin.nix
    ./claude.nix
    ./cottage.nix
    ./cutter.nix
    ./despacer.nix
    ./direnv.nix
    ./findbar.nix
    ./fish.nix
    ./fzf.nix
    ./gallery-dl.nix
    ./gh.nix
    ./ghostty.nix
    ./git.nix
    ./gitwatch.nix
    ./glow.nix
    ./ideavim.nix
    ./infat.nix
    ./infuse.nix
    ./jira.nix
    ./k9s.nix
    ./karabiner.nix
    ./lsd.nix
    ./mark.nix
    ./meter.nix
    ./mission.nix
    ./msgvault.nix
    ./neovide.nix
    ./nvim.nix
    ./op.nix
    ./orchard.nix
    ./plan.nix
    ./readline.nix
    ./relayrunner.nix
    ./rex.nix
    ./ripgrep.nix
    ./rumdl.nix
    ./sessionizer.nix
    ./thaw.nix
    ./ssh.nix
    ./sketchybar.nix
    ./starship.nix
    ./stylua.nix
    ./tail.nix
    ./ticker.nix
    ./tmignore.nix
    ./tmux.nix
    ./vale.nix
    ./worktrunk.nix
    ./yt-dlp.nix
    ./zed.nix
  ];

  home = {
    inherit username;
    homeDirectory = "/Users/${username}";

    # Set once to the HM version used when first applying.
    # Never change this — it tells HM which backwards-incompatible state migrations to skip.
    stateVersion = "25.11";

    # We run
    # nixpkgs-unstable with home-manager master
    #
    # Right after a NixOS release their version strings disagree. (unstable bumps to the next cycle while HM master lags).
    # Silence the warning
    enableNixpkgsReleaseCheck = false;
  };

  # XDG paths. programs.aerospace needs xdg.enable = true to write its config
  # to $XDG_CONFIG_HOME/aerospace/aerospace.toml instead of the legacy
  # ~/.aerospace.toml. Other HM modules use xdg.configFile directly and are
  # unaffected by this flag.
  xdg.enable = true;
}
