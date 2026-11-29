# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ lib, ... }:
{
  flake.modules.nixos.pc = {
    services.avahi = {
      # ^^ Needed to allow samba to automatically register mDNS records (without the need for an `extraServiceFile`
      nssmdns4 = true;
      # ^^ Not one hundred percent sure if this is needed- if it aint broke, don't fix it
      enable = true;
      openFirewall = true;
      settings = {
        publish."disable-publishing" = false;
        publish.publish-addresses = true;
      };
    };
    networking.firewall.enable = lib.mkDefault true;
    networking.firewall.allowPing = true;
  };
}
