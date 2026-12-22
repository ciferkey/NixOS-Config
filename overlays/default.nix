# This file defines overlays
{inputs, ...}: {
  # This one brings our custom packages from the 'pkgs' directory
  additions = final: _prev: import ../pkgs {pkgs = final;};

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: prev:
    (import ./mcp-nixos.nix final prev)
    // (import ./pangolin-cli.nix final prev);

  # Applied by home-manager only; keep out of `modifications`, which is system-wide.
  tg = import ./tg.nix {inherit inputs;};
}
