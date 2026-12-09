# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  # This adds all the packages in the environment
  # required to get uniform look on themes
  flake.modules.nixos.graphical =
    { pkgs, ... }:
    {
      qt = {
        enable = true;
        platformTheme = "qt5ct";
        style = "breeze";
      };
      environment.systemPackages = [
        # fallback
        pkgs.hicolor-icon-theme

        # gtk
        pkgs.nwg-look
        pkgs.adw-gtk3
        pkgs.adwaita-icon-theme

        # qt5
        pkgs.kdePackages.plasma-integration.qt5

        # qt6
        pkgs.kdePackages.breeze-icons

        pkgs.kdePackages.kio
        pkgs.kdePackages.plasma-integration
        pkgs.kdePackages.systemsettings
        pkgs.kdePackages.plasma-integration
        pkgs.kdePackages.flatpak-kcm
      ];
    };
}
