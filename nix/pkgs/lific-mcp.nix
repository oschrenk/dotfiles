{ writeShellApplication, lific }:

# Reads the API key at runtime, so no MCP config file holds it.
writeShellApplication {
  name = "lific-mcp";
  runtimeInputs = [ lific ];
  text = ''
    LIFIC_API_KEY="$(<"$HOME/.config/lific/token")"
    export LIFIC_API_KEY
    exec lific mcp --remote --url https://lific.lab.oschrenk.gt "$@"
  '';
}
