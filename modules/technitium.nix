# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_: {
  flake.modules.nixos.homelab =
    { config, lib, ... }:
    let
      username =
        config.systemd.services.technitium-dns-server.serviceConfig.User or "technitium-dns-server";
      port = 5380;
    in
    {
      services.technitium-dns-server = {
        enable = true;
        openFirewall = true;
        firewallTCPPorts = [ 53 ];
      };
      systemd.services.technitium-dns-server.serviceConfig.RuntimeDirectory = "technitium";
      services.postgresql = {
        ensureDatabases = [ username ];
        ensureUsers = [
          {
            name = username;
            ensureDBOwnership = true;
          }
        ];
      };
      services.tailscale.serve.services.tcdns.endpoints."tcp:443" =
        "tls-terminated-tcp://localhost:${port |> lib.toString}";
    };
}
