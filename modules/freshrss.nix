# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
#

{ inputs, ... }: {
  flake.modules.nixos.homelab =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      username = config.services.freshrss.user or "freshrss";
      port = lib.toString 80; # always http
      tailnet_name = "curlew-rankine.ts.net";
      virtualHost = "${username}.${tailnet_name}";
      inherit (pkgs) freshrss-extensions;
      inherit (freshrss-extensions) youtube reddit-image;
    in
    {
      services.postgresql = {
        enable = true;
        ensureDatabases = [ username ];
        ensureUsers = [
          {
            name = username;
            ensureDBOwnership = true;
          }
        ];
      };

      users.users.${config.services.caddy.user}.extraGroups = [ config.services.tailscaleAuth.group ];

      services.caddy.globalConfig = ''
        servers {
          listener_wrappers {
            proxy_protocol {
              timeout 2s
              allow 127.0.0.1/24 ::1/128
              deny 10.0.0.0/8
              fallback_policy reject
            }
            tls
          }
        }
      '';
      services.caddy.virtualHosts."${virtualHost}".extraConfig = ''
        # Forward Auth
        forward_auth unix/${config.services.tailscaleAuth.socketPath} {
        uri /auth
        header_up Remote-Addr {remote_host}
        header_up Remote-Port {remote_port}
        header_up Original-URI {uri}
        copy_headers {
          Tailscale-User>X-Webauth-User
          Tailscale-Name>X-Webauth-Name
          Tailscale-Login>X-Webauth-Login
          Tailscale-Tailnet>X-Webauth-Tailnet
          Tailscale-Profile-Picture>X-Webauth-Profile-Picture
          }
        }
      '';

      services.tailscaleAuth.enable = true;
      services.tailscale = {
        permitCertUid = config.services.caddy.user;
      };
      # {
      #   locations."~ ^.+?\\.php(/.*)?$".fastcgiParams = {
      #     REMOTE_USER = "$http_tailscale_user_login";
      #   };
      # };

      services.freshrss = {
        enable = true;
        baseUrl = "https://${virtualHost}";
        api.enable = true;
        authType = "http_auth";
        passwordFile = "/run/secrets/freshrss";
        webserver = "caddy";
        inherit virtualHost;
        extensions = [
          youtube

          reddit-image

          (freshrss-extensions.buildFreshRssExtension {
            FreshRssExtUniqueId = "xExtension-Af_Readability";
            pname = "xExtension-Af_Readability";
            inherit (inputs._meta.freshrss-af-readability-src) version;
            src = inputs.freshrss-af-readability-src;
          })
        ];
        database = {
          type = "pgsql";
          host = "/run/postgresql";
        };
      };

      services.tailscale.serve.services.freshrss.endpoints."tcp:443" = "tcp://localhost:${port}";
    };
}
