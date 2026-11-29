# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ lib, ... }:
{
  perSystem =
    {
      inputs',
      pkgs,
      config,
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        TACK_NIX_CONF_TOKENS = "1";
        packages =
          lib.attrValues {
            inherit (config.packages) jujutsu-pc;
            inherit (inputs'.tack.packages) tack;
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
      };
    };
}
