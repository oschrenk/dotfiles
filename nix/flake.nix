{
  description = "Oliver's nix-darwin configuration";

  inputs = {
    # unstable ensures nix-darwin modules and packages don't break on missing
    # nixpkgs features; switch to nixpkgs-stable if you prefer slower updates
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    # pin nix-darwin to the same nixpkgs to avoid a second copy on disk
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager";
    # pin home-manager to the same nixpkgs to avoid a second copy on disk
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nix-plist-manager.url = "github:sushydev/nix-plist-manager";
    # pin to the same nixpkgs to avoid a second copy on disk
    nix-plist-manager.inputs.nixpkgs.follows = "nixpkgs";
    claude-code.url = "github:sadjow/claude-code-nix";
    claude-code.inputs.nixpkgs.follows = "nixpkgs";
    codex-cli.url = "github:sadjow/codex-cli-nix";
    codex-cli.inputs.nixpkgs.follows = "nixpkgs";
    nix-apple-container.url = "github:halfwhey/nix-apple-container";
    nix-apple-container.inputs.nixpkgs.follows = "nixpkgs";
    # Own tools. Deliberately NOT following our nixpkgs: each builds against the
    # nixpkgs it locked, which is the build oschrenk.cachix.org actually holds
    # (trusted in modules/darwin/nix.nix). Adding `follows` rebases them onto our
    # nixpkgs, changes the derivation hash and turns every rebuild into a Go
    # compile. Their home-manager modules still evaluate against our pkgs, since
    # home-manager is configured with useGlobalPkgs.
    # Shared secretspec reader, consumed by modules/darwin/secrets.nix. Its
    # nixpkgs only serves its own checks, so following ours costs nothing.
    secretspec.url = "github:oschrenk/secretspec.nix";
    secretspec.inputs.nixpkgs.follows = "nixpkgs";
    arbol.url = "github:oschrenk/arbol";
    arto.url = "github:oschrenk/arto";
    cutter.url = "github:oschrenk/cutter";
    infuse.url = "github:oschrenk/infuse";
    mark.url = "github:oschrenk/mark";
    meter.url = "github:oschrenk/meter";
    mission.url = "github:oschrenk/mission";
    orchard.url = "github:oschrenk/orchard";
    oschrenk-pkgs.url = "git+ssh://git@github.com/oschrenk/pkgs";
    plan.url = "github:oschrenk/plan.swift";
    private.url = "git+ssh://git@github.com/oschrenk/private.nix";
    sessionizer.url = "github:oschrenk/sessionizer";
    thaw.url = "github:oschrenk/thaw";
  };

  outputs =
    {
      nix-darwin,
      nixpkgs,
      home-manager,
      nix-plist-manager,
      ...
    }@inputs:
    {
      # Official Nix formatter: https://github.com/NixOS/nixfmt
      # nixfmt-rfc-style in nixpkgs is the same tool, just a confusing alias
      # Run with: nix fmt
      formatter.aarch64-darwin = nixpkgs.legacyPackages.aarch64-darwin.nixfmt-tree;

      # Entered through the root .envrc (`use flake ./nix`).
      # Run with: task fmt, task lint
      devShells.aarch64-darwin.default =
        let
          pkgs = nixpkgs.legacyPackages.aarch64-darwin;
        in
        pkgs.mkShell {
          packages = with pkgs; [
            deadnix # nix, find dead code
            nixfmt # nix, official formatter
            secretspec # secrets, resolves secretspec.toml
            statix # nix, lints and anti-patterns
            (runCommand "bsd-sed" { } "mkdir -p $out/bin; ln -s /usr/bin/sed $out/bin/sed") # sed, BSD before stdenv gnused
          ];
        };

      darwinConfigurations = {
        "Olivers-MaxBook" = nix-darwin.lib.darwinSystem {
          specialArgs = inputs;
          modules = [
            inputs.private.modules.identity
            inputs.private.modules.tailnet
            ./host.nix
            ./options.nix
            ./modules/common.nix
            ./modules/darwin/nix.nix
            ./modules/packages.nix
            inputs.oschrenk-pkgs.darwinModules.opnix
            nix-plist-manager.darwinModules.default
            ./modules/darwin/secrets.nix
            ./modules/darwin/brew/settings.nix
            ./modules/shell.nix
            ./modules/darwin/defaults/system/dock.nix
            ./modules/darwin/defaults/system/finder.nix
            ./modules/darwin/defaults/system/general.nix
            ./modules/darwin/defaults/system/appearance.nix
            ./modules/darwin/defaults/system/loginwindow.nix
            ./modules/darwin/defaults/system/privacy-and-security.nix
            ./modules/darwin/defaults/system/screenshots.nix
            ./modules/darwin/defaults/system/siri.nix
            ./modules/darwin/defaults/system/timemachine.nix
            ./modules/darwin/defaults/apps/com.apple.ical.nix
            ./modules/darwin/defaults/apps/com.apple.maps.nix
            ./modules/darwin/defaults/apps/com.reederapp.5.macos.nix
            ./modules/darwin/defaults/apps/com.jetbrains.intellij.nix
            ./modules/darwin/defaults/apps/com.nordvpn.nordvpn.nix
            ./modules/darwin/defaults/apps/com.sproutcube.shortcat.nix
            ./modules/darwin/defaults/apps/com.colliderli.iina.nix
            ./modules/darwin/defaults/apps/com.apple.mail.nix
            ./modules/darwin/defaults/apps/com.apple.safari.nix
            ./modules/darwin/defaults/apps/com.henrikruscon.klack.nix
            ./modules/darwin/defaults/apps/com.pauldavis.crest.nix
            ./modules/darwin/defaults/apps/com.superlogical.rex.nix
            ./modules/darwin/defaults/apps/io.tailscale.ipn.macsys.nix
            ./modules/darwin/networking.nix
            ./modules/darwin/java.nix
            inputs.nix-apple-container.darwinModules.default
            ./modules/darwin/container.nix
            ./hosts/maxbook.nix
            home-manager.darwinModules.home-manager
            ./modules/home-manager.nix
          ];
        };

        "Olivers-AirBook" = nix-darwin.lib.darwinSystem {
          specialArgs = inputs;
          modules = [
            inputs.private.modules.identity
            inputs.private.modules.tailnet
            ./host.nix
            ./options.nix
            ./modules/common.nix
            ./modules/darwin/nix.nix
            ./modules/packages.nix
            inputs.oschrenk-pkgs.darwinModules.opnix
            nix-plist-manager.darwinModules.default
            ./modules/darwin/secrets.nix
            ./modules/darwin/brew/settings.nix
            ./modules/shell.nix
            ./modules/darwin/defaults/system/dock.nix
            ./modules/darwin/defaults/system/finder.nix
            ./modules/darwin/defaults/system/general.nix
            ./modules/darwin/defaults/system/appearance.nix
            ./modules/darwin/defaults/system/loginwindow.nix
            ./modules/darwin/defaults/system/privacy-and-security.nix
            ./modules/darwin/defaults/system/screenshots.nix
            ./modules/darwin/defaults/system/siri.nix
            ./modules/darwin/defaults/system/timemachine.nix
            ./modules/darwin/defaults/apps/com.apple.ical.nix
            ./modules/darwin/defaults/apps/com.apple.maps.nix
            ./modules/darwin/defaults/apps/com.reederapp.5.macos.nix
            ./modules/darwin/defaults/apps/com.jetbrains.intellij.nix
            ./modules/darwin/defaults/apps/com.nordvpn.nordvpn.nix
            ./modules/darwin/defaults/apps/com.sproutcube.shortcat.nix
            ./modules/darwin/defaults/apps/com.colliderli.iina.nix
            ./modules/darwin/defaults/apps/com.apple.mail.nix
            ./modules/darwin/defaults/apps/com.apple.safari.nix
            ./modules/darwin/defaults/apps/com.henrikruscon.klack.nix
            ./modules/darwin/defaults/apps/com.pauldavis.crest.nix
            ./modules/darwin/defaults/apps/com.superlogical.rex.nix
            ./modules/darwin/defaults/apps/io.tailscale.ipn.macsys.nix
            ./modules/darwin/networking.nix
            ./modules/darwin/java.nix
            inputs.nix-apple-container.darwinModules.default
            ./modules/darwin/container.nix
            ./hosts/airbook.nix
            home-manager.darwinModules.home-manager
            ./modules/home-manager.nix
          ];
        };
      };
    };
}
