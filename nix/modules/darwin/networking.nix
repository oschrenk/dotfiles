_:
{
  # nix-darwin owns DNS servers and search domains of every listed service.
  networking = {
    knownNetworkServices = [
      "Wi-Fi"
      "USB 10/100/1G/2.5G LAN"
      "USB 10/100/1000 LAN"
    ];
    dns = [ "9.9.9.9" ];
    # macOS 27.3 ignores Tailscale's supplemental search domain for short names.
    search = [ "tail1b5360.ts.net" ];
  };
}
