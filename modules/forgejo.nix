# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_: {
  flake.modules.nixos.homelab =
    { config, lib, ... }:
    let
      cfg = config.services.forgejo;
      srv = cfg.settings.server;
      basename = "curlew-rankine.ts.net";
      secretsPath = "forgejo-runner/server/connections/forgejo";
    in
    {
      sops.secrets = {
        "${secretsPath}/token" = { };
      };
      services.forgejo = {
        enable = true;
        database = {
          type = "postgres";
        };
        settings = {
          server = {
            DOMAIN = "git.${basename}";
            ROOT_URL = "https://${srv.DOMAIN}";
            HTTP_PORT = 3000;
            SSH_PORT = lib.lists.head config.services.openssh.ports;
          };
          service = {
            DISABLE_REGISTRATION = true;
          };
          actions = {
            ENABLED = true;
            DEFAULT_ACTIONS_URL = "github";
          };
        };
      };
      services.forgejo-runner.instances.elysium_1 = {
        enable = true;
        secrets.server.connections.forgejo = {
          token_url = config.sops.secrets."${secretsPath}/token".path;
        };
        settings.server.connections.forgejo = {
          url = srv.ROOT_URL;
          uuid = "c967ec14-16bb-4a75-86d1-ac10f5c267ec";
        };
        settings.runner.labels = [
          # provide a debian base with nodejs for actions
          "debian-latest:docker://node:current"
          # fake the ubuntu name, because node provides no ubuntu builds
          "ubuntu-latest:docker://node:current"
          # provide native execution on the host
          # "native:host"
        ];
      };
    };
}
