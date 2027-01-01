# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  lib,
  inputs,
  withSystem,
  ...
}:
let
  inherit (inputs) treefmt-nix;
in
{
  imports = [
    # Optional: use external flake logic, e.g.
    treefmt-nix.flakeModule
  ];

  # NOTE debug is always true for lsp support
  debug = true;

  flake.modules.nixos.pc = { config, ... }: {
    _module.args.pkgsUnstable = withSystem config.nixpkgs.hostPlatform.system (
      { pkgsUnstable }: pkgsUnstable
    );
  };
  perSystem =
    {
      pkgs,
      system,
      inputs',
      ...
    }:
    let
      bizhub-225i = inputs."bizhub-225i";
      pkgsBuilder =
        {
          src,
          overlays ? [ ],
          config ? { },
        }:
        import src {
          inherit system overlays;
          config = {
            allowUnfree = true;
          }
          // config;
        };
    in
    {

      _module.args = {
        pkgs = pkgsBuilder {
          src = inputs.nixpkgs;
          overlays = [
            inputs.affinity-nix.overlays.default
          ];
        };

        pkgsUnstable = pkgsBuilder {
          src = inputs.unstable;
          overlays = [
            inputs.affinity-nix.overlays.default
          ];
        };
      };
      packages = {
        bizhub-225i = pkgs.callPackage ../../pkgs/bizhub-225i.nix { src = bizhub-225i; };
        nix-fast-build = inputs'.nix-fast-build.packages.default;
        celler = inputs'.celler.packages.default;
        tack = inputs'.tack.packages.default;
      };
      treefmt.programs =
        lib.genAttrs
          [
            "actionlint"
            "deadnix"
            "flake-edit"
            "nixfmt"
            "prettier"
            "shfmt"
            "sqlfluff"
            "sqlfluff-lint"
            "statix"
            "taplo"
            "typstyle"
            "zizmor"
          ]
          (_: {
            enable = true;
          })
        // {
          sqlfluff.dialect = "postgres";
        };
      treefmt.settings.excludes = [
        "**/*.layout.json"
        "secrets/*"
        ".sops.yaml"
        "**/facter.json"
        "_**"
        ".tack/*"
      ];
      wrappers.pkgs = pkgs;
    };

  systems = [
    "aarch64-linux"
    "x86_64-linux"
  ];
}
