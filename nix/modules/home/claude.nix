# Claude Code configuration, for both profiles.
# Migrated from chezmoi (home/private_dot_config/claude/).
{
  config,
  osConfig,
  lib,
  ...
}:
let
  dotfiles = osConfig.my.host.dotfiles;

  # One symlink per managed entry, never one for the profile directory. Claude
  # Code keeps its state in the same directory: sessions, projects, plans,
  # history.jsonl, caches and more, none of which belongs in a repository.
  # Naming what is wanted is also what replaces the .chezmoiignore files this
  # tree used to need, which had grown to twenty lines.
  link =
    profile: entries:
    lib.listToAttrs (
      map (entry: {
        name = ".config/claude/${profile}/${entry}";
        value.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/claude/${profile}/${entry}";
      }) entries
    );
in
{
  # The two profiles do not hold the same things, so they get their own lists
  # rather than one list applied twice.
  home.file =
    link "personal" [
      "CLAUDE.md"
      "commands"
      "keybindings.json"
      "output-styles"
      "settings.json"
      "skills"
    ]
    // link "work" [
      ".envrc"
      "CLAUDE.md"
      "keybindings.json"
      "output-styles"
      "settings.json"
      "skills"
    ]
    // {
      # Hooks are shared between the profiles, so the source sits above them in
      # config/claude/hooks and each profile links it as $CLAUDE_CONFIG_DIR/hooks,
      # which is the path the settings.json hook commands use.
      ".config/claude/personal/hooks".source =
        config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/claude/hooks";
      ".config/claude/work/hooks".source =
        config.lib.file.mkOutOfStoreSymlink "${dotfiles}/config/claude/hooks";
    };

  # Every tree deployed this way points at the working copy, so a wrong or
  # missing clone leaves dangling symlinks rather than an error: neovim would
  # start with no config and Claude Code with no skills, both silently. Fail the
  # activation instead.
  home.activation.checkDotfilesPath = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
    if [ ! -d "${dotfiles}/config" ]; then
      echo "my.host.dotfiles is ${dotfiles}, which has no config/ directory." >&2
      echo "Clone the repository there, or correct the value in nix/host.nix." >&2
      exit 1
    fi
  '';

  # Claude Code reads .claude/CLAUDE.md from every parent directory of the
  # working directory, whatever CLAUDE_CONFIG_DIR says. A ~/.claude link to one
  # profile makes every session under $HOME load that profile's CLAUDE.md too.
  home.activation.noDotClaude = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ -L "$HOME/.claude" ]; then
      run rm "$HOME/.claude"
    elif [ -e "$HOME/.claude" ]; then
      echo "$HOME/.claude exists and is not a symlink; move its contents into a profile under ~/.config/claude." >&2
      exit 1
    fi
  '';
}
