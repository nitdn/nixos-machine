# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{
  inputs,
  ...
}:
{
  flake = {
    wrappers.nushell-pc =
      { wlib, pkgs, ... }:
      let
        zoxide-nushell =
          pkgs.runCommand "zoxide.nu"
            {
              nativeBuildInputs = [ pkgs.zoxide ];
            }
            /* nu */ ''
              zoxide init nushell > $out
            '';
      in
      {
        imports = [ wlib.wrapperModules.nushell ];
        "config.nu".content = /* nu */ ''
          source ${zoxide-nushell}

          alias y = yazi

          $env.config = ($env.config | upsert hooks.env_change.PWD {
            [
                {
                  condition: {|before, after|
                    ($after | path join "scripts" "mod.nu" | path exists)
                  }
                  code: 'overlay use --reload scripts'
                }

                {
                  condition: {|before, after| (
                    ($before != null)

                    and ($before | path join "scripts" "mod.nu" | path exists)

                    and not ($after | path join "scripts" "mod.nu" | path exists)
                  )}
                  code: 'overlay hide --keep-env [ PWD ] scripts'
                }
            ]
          })
        '';
      };
    modules.nixos.pc =
      {
        pkgs,
        config,
        ...
      }:
      {
        wrappers.nushell-pc = {
          enable = true;
          "config.nu".content = config.programs.cade.shellSnippets.nushell;
        };
        imports = [ inputs.cade.nixosModules.default ];
        programs.cade = {
          enable = true;
        };
        environment.shells = [
          pkgs.stdenv.builder
          config.wrappers.nushell-pc.wrapper
        ];
      };
  };
}
