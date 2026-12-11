# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_:
let
  affinity = { pkgs, ... }: {
    nix.settings = {
      substituters = [ "https://cache.forall.systems" ];
      trusted-public-keys = [
        "cache.forall.systems:5PmD7QO4MSF8YgyRZtkSGXRDo96H3bybIf2SsQh8ScI="
      ];
    };
    environment.systemPackages = [ pkgs.affinity-v3 ];
  };
  productivity =
    {
      pkgs,
      lib,
      config,
      ...
    }:
    let
      cfg = config.hardware.graphics;

    in
    lib.mkIf cfg.enable {
      programs.kdeconnect = {
        enable = true;
      };
      environment.systemPackages = [
        pkgs.naps2
        pkgs.hunspell
        pkgs.hunspellDicts.en-gb-large
        pkgs.mesa.opencl
        pkgs.krita
        pkgs.faugus-launcher
        pkgs.wpsoffice-cn
        pkgs.libreoffice-qt
        # pkgs.affinity-v3
      ];
      i18n.inputMethod = {
        enable = true;
        type = "fcitx5";
        fcitx5.waylandFrontend = true;
        fcitx5.addons = [
          pkgs.fcitx5-openbangla-keyboard
        ];
      };
      environment.variables = {
        QT_IM_MODULE = "fcitx";
      };
      fonts.packages = [
        pkgs.corefonts
        pkgs.winePackages.fonts
      ];
    };
in
{
  flake.modules.nixos = {
    work.imports = [
      productivity
      affinity
    ];
    tjmaxxer = productivity;
  };
}
