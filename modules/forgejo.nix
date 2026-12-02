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
      # veth addressing is only plumbing so the private network has a route.
      # Services are always addressed by their MagicDNS name, never by these
      # addresses, so adding another *.ts.net service needs no changes here.
      hostAddress = "192.168.100.10";
      localAddress = "192.168.100.11";
      # The host-side veth is "ve-<container name>" cut to 15 characters
      # ("ve-forgejo-runn"; the full name is only an altname, which nftables
      # does not match), so rules select it by prefix.
      runnerIf = "ve-forgejo-*";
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

      networking.nat = {
        enable = true;
        # Use "ve-*" when using nftables instead of iptables
        internalInterfaces = [ "ve-*" ];
        externalInterface = "bond0";
        # Lazy IPv6 connectivity for the container
        enableIPv6 = true;
      };

      # NAT above only masquerades out of bond0. Tailnet traffic leaves through
      # tailscale0, and without this the container's private source address goes
      # onto the tailnet un-NATed, so replies never come back (this also breaks
      # MagicDNS at 100.100.100.100).
      networking.nftables.tables.forgejo-runner-nat = {
        family = "inet";
        content = ''
          chain post {
            type nat hook postrouting priority srcnat; policy accept;
            iifname "${runnerIf}" oifname "${config.services.tailscale.interfaceName}" masquerade comment "forgejo-runner to tailnet"
          }
        '';
      };

      # Tailnet traffic is routed through the host to tailscale0, so it hits
      # the forward hook instead of the input hook. Forward filtering is off
      # today, but keep the rule so enabling it later cannot lock the runner
      # out of MagicDNS or the services it resolves.
      networking.firewall.extraForwardRules = ''
        iifname "${runnerIf}" oifname "${config.services.tailscale.interfaceName}" accept comment "forgejo-runner tailnet"
      '';

      # The services live on this host, so the runner reaches them through the
      # host's own tailnet address: that is input traffic, not forwarded. Allow
      # only Caddy (Forgejo, cache) and its 8443 listener (Garage redirect).
      networking.firewall.extraInputRules = ''
        iifname "${runnerIf}" tcp dport { 443, 8443 } accept comment "forgejo-runner to caddy"
      '';

      containers.forgejo-runner = {
        privateNetwork = true;
        # The runner only dials out, so nothing is published from the container.
        # Port forwardings here would DNAT host traffic into a container with
        # no listener and could shadow Caddy (443) or Garage (8443).
        inherit hostAddress localAddress;
        hostAddress6 = "fc00::1";
        localAddress6 = "fc00::2";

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
            # Tailscale runs on the host. These are Tailscale's fixed MagicDNS
            # resolver addresses (not per-service IPs); the host forwards the
            # queries to tailscaled, which also resolves non-tailnet names.
            networking.nameservers = [
              "100.100.100.100"
              "fd7a:115c:a1e0::53"
            ];
            networking.search = [ basename ];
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
                # This is also what jobs receive as GITHUB_SERVER_URL, so it
                # must be reachable from inside the runner container.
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
