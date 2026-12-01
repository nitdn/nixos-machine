# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{ inputs, ... }:
{
  flake.modules.nixos.homelab =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.services.forgejo;
      srv = cfg.settings.server;
      basename = "curlew-rankine.ts.net";
      secretsPath = "forgejo-runner/server/connections";
      # nspawn reads this as host root and hands it to the container as a systemd credential.
      forgejoTokenFile = config.sops.secrets."${secretsPath}/forgejo/token".path;
      codebergTokenFile = config.sops.secrets."${secretsPath}/codeberg/token".path;
      forgejoCredsFile = "/run/credentials/@system/forgejo-runner-token";
      codebergCredsFile = "/run/credentials/@system/codeberg-runner-token";
      inherit (config.system) stateVersion;
      inherit (pkgs.stdenv.hostPlatform) system;
    in
    {
      sops.secrets."${secretsPath}/forgejo/token" = { };
      sops.secrets."${secretsPath}/codeberg/token" = { };

      # The runner container uses this host's nix-daemon, so the host does the
      # fetching and has to trust these caches.
      nix.settings = {
        fallback = true;
        extra-substituters = [
          "https://cache.manic.systems/"
          "https://cache.forall.systems/"
          "https://nix-community.cachix.org/"
          "https://cache.curlew-rankine.ts.net/cache-1"
        ];
        extra-trusted-public-keys = [
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "cache.manic.systems-1:s6OZanN8Us8vRi0jVivP3qlMn0cYHBjBALKrNe5nH8s="
          "cache.forall.systems:5PmD7QO4MSF8YgyRZtkSGXRDo96H3bybIf2SsQh8ScI="
          "cache-1:RcZktvtIEXmBcRCaE0SfZziL5OmR153UJHJXf5I+euA="
        ];
      };

      services.forgejo = {
        enable = true;
        package = pkgs.forgejo;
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

      # Jobs run directly inside this container (`:host` label), which shares the
      # host's network (tailnet and MagicDNS just work), store and nix-daemon.
      containers.forgejo-runner = {
        autoStart = true;
        ephemeral = true;
        privateUsers = "pick"; # container root is an unprivileged uid on the host
        extraFlags = [
          "--load-credential=forgejo-runner-token:${forgejoTokenFile}"
          "--load-credential=codeberg-runner-token:${codebergTokenFile}"
        ];
        config =
          { pkgs, ... }:
          {
            system.stateVersion = stateVersion;
            nix.settings.extra-experimental-features = [
              "nix-command"
              "flakes"
              "pipe-operators"
            ];
            services.forgejo-runner.instances.elysium_1 = {
              enable = true;
              secrets.server.connections.forgejo.token_url = forgejoCredsFile;
              secrets.server.connections.codeberg.token_url = codebergCredsFile;
              settings.server.connections.forgejo = {
                url = srv.ROOT_URL;
                uuid = "c967ec14-16bb-4a75-86d1-ac10f5c267ec";
              };
              settings.server.connections.codeberg = {
                url = "https://codeberg.org/";
                uuid = "ed876984-3a61-4c6b-8ef4-a1e2e752e92a";
              };
              settings.runner.labels = [ "nixos:host" ];
              hostPackages =
                with pkgs;
                [
                  bash
                  coreutils
                  curl
                  findutils
                  gawk
                  gnugrep
                  gnused
                  gnutar
                  gzip
                  jq
                  nix
                  nodejs
                  xz
                ]
                ++ [
                  inputs.nix-fast-build.packages.${system}.nix-fast-build
                  inputs.celler.packages.${system}.celler
                ];
            };
          };
      };
    };
}
