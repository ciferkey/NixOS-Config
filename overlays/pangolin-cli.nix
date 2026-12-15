# fosrl/cli#74: completion output includes a banner and HOME errors (see workarounds.md).
_final: prev: {
  pangolin-cli = prev.pangolin-cli.overrideAttrs (old: {
    postInstall =
      (old.postInstall or "")
      + ''
        for f in $out/share/fish/vendor_completions.d/pangolin.fish \
                 $out/share/bash-completion/completions/pangolin.bash \
                 $out/share/zsh/site-functions/_pangolin; do
          sed -i '0,/^#/{/^#/!d}' "$f"
        done
      '';
  });
}
