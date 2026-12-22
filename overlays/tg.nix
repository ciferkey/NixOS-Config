# Tangled forge CLI (tg) and its stdio MCP server (tgmcp).
{inputs}: final: prev: {
  inherit (inputs.tg.packages.${prev.stdenv.hostPlatform.system}) tg tgmcp;
}
