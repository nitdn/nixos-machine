# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ lib, ... }:
{
  perSystem =
    {
      pkgs,
      config,
      ...
    }:
    {
      devShells.default = pkgs.mkShell (finalAttrs: {
        TACK_NIX_CONF_TOKENS = "1";
        VISUAL = "nvim";
        SOPS_EDITOR = finalAttrs.VISUAL;
        packages =
          lib.attrValues {
            inherit (config.packages) jujutsu-pc tack nvim-baseline;
            inherit (pkgs)
              dix
              github-cli
              hydra-check
              jq
              kdlfmt
              meld
              nixd
              nufmt
              onefetch
              pandoc
              reuse
              sops
              tinymist
              tokei
              vscode-langservers-extracted
              yaml-language-server
              ;
          }
          ++ lib.attrValues config.treefmt.build.programs;
      });
    };
}
