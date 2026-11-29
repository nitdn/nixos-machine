# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
_: {
  flake.modules.nixos.homelab =
    { config, pkgs, ... }:
    let
      api_port = 3900;
      base_url = "curlew-rankine.ts.net";
      public_url = "disko-elysium.${base_url}:8443";
    in
    {
      config = {
        # Must contain: GARAGE_RPC_SECRET=<openssl rand -hex 32>
        sops.secrets."garage-env" = {

          restartUnits = [ "garage.service" ];
        };

        services.garage = {
          enable = true;
          package = pkgs.garage_2;
          environmentFile = config.sops.secrets."garage-env".path;

          settings = {
            replication_factor = 1;
            rpc_bind_addr = "[::]:${api_port + 1 |> toString}";
            s3_api = {
              s3_region = "garage";
              public_endpoint = "https://${public_url}";
              api_bind_addr = "[::]:${api_port |> toString}";
            };
          };
        };

        services.caddy.virtualHosts.${public_url} = {
          serverAliases = [
            "garage.${base_url}"
          ];
          extraConfig = ''
            reverse_proxy :3900 {
              # health_uri       /health
              # health_port      3903
              #health_interval 15s
              #health_timeout  5s
            }
          '';
        };
      };
    };
}
