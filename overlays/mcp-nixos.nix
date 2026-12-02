# utensils/mcp-nixos#225: readOnlyHint on tools (see workarounds.md).
final: prev: {
  mcp-nixos = prev.mcp-nixos.overridePythonAttrs (old: {
    patches =
      (old.patches or [])
      ++ [
        (final.fetchpatch {
          url = "https://github.com/utensils/mcp-nixos/commit/f9179176e64003dbe3a1e1b6817860b5077483a9.patch";
          includes = ["mcp_nixos/server.py"]; # skip the new test file
          hash = "sha256-lZTu1OMypfJoeVt6YJVCTsVfl+CNhgcGwuT1PcunfbM=";
        })
      ];
  });
}
