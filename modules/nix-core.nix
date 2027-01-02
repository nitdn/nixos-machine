# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

let
  nixCore = { config, ... }: {
    nix.optimise.automatic = true;
    nix.settings.accept-flake-config = false;
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
      "pipe-operators"
    ];
    nix.settings.extra-sandbox-paths = [ config.programs.ccache.cacheDir ];
    programs.ccache.enable = true;
  };
in
{
  flake.modules.nixos = {
    pc = nixCore;
    vps = nixCore;
  };
}
