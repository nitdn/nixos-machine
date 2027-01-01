# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ lib, ... }:
let
  podman = _: {
    virtualisation = {
      containers.enable = true;
      podman = {
        enable = true;
        dockerCompat = true;
        defaultNetwork.settings = {
          dns_enabled = true; # Required for containers under podman-compose to be able to talk to each other.
        };
      };
    };
  };
in
{
  flake.modules.nixos.pc =
    { pkgs, config, ... }:
    {
      imports = [ podman ];
      environment.systemPackages = lib.mkIf config.hardware.graphics.enable [ pkgs.distrobox ];
      users.groups.podmanRun = { };

      users.users.podmanRun = {
        group = "podmanRun";
        isSystemUser = true;
        linger = true;
        # Podman stores everything in the user's home
        home = "/var/lib/podmanRun";
        createHome = true;
        # needs to be enabled before Podman's first run as the user
        autoSubUidGidRange = true;
      };

    };
}
