# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#
_:
let
  svcHostname = "status.curlew-rankine.ts.net";
in
{
  flake.modules.nixos = {
    homelab =
      {
        pkgs,
        config,
        lib,
        ...
      }:
      let
        cfg = config.services.beszel.hub;
      in
      {
        systemd.services.beszel-hub.serviceConfig = {
          ExecStartPre = lib.mkForce [
            "${cfg.package}/bin/beszel-hub migrate up"
            "${cfg.package}/bin/beszel-hub migrate history-sync"
          ];
        };
        services.beszel.hub = {
          enable = true;
          package = pkgs.beszel;
          environment = {
            APP_URL = "https://${svcHostname}";
            TRUSTED_AUTH_HEADER = "Tailscale-User-Login";
            TRUSTED_PROXY_IPS = "127.0.0.1, ::1, 100.64.0.0/16";
          };
        };
      };
    pc =
      {
        config,
        pkgs,
        ...
      }:
      {
        sops.secrets.beszel = { };
        services.beszel.agent = {
          package = pkgs.beszel;
          enable = true;
          smartmon.enable = true;
          environmentFile = config.sops.secrets.beszel.path;
        };
      };
  };
}
