# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ config, ... }:
let
  inherit (config.meta) username;

in
{
  flake.modules.nixos = {
    graphical = _: {
      # services.displayManager.plasma-login-manager.enable = true;
      services.displayManager.noctalia-greeter = {
        enable = true;
        settings = {
          user.default = username;
        };
      };
      services.userdbd.silenceHighSystemUsers = true;
    };

  };
}
