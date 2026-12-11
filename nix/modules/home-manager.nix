{
  config,
  arbol,
  arto,
  cutter,
  infuse,
  mark,
  meter,
  mission,
  orchard,
  plan,
  sessionizer,
  thaw,
  nix-plist-manager,
  ...
}:

{
  home-manager = {
    # use nix-darwin's pkgs, not a separate HM nixpkgs instance
    useGlobalPkgs = true;
    # install home.packages into system profile, not ~/.nix-profile
    useUserPackages = true;
    sharedModules = [ nix-plist-manager.homeManagerModules.default ];
    # pass username to all HM modules
    extraSpecialArgs = {
      username = config.system.primaryUser;
      inherit
        arbol
        arto
        cutter
        infuse
        mark
        meter
        mission
        orchard
        plan
        sessionizer
        thaw
        ;
    };
    users.${config.system.primaryUser} = import ./home;
  };
}
