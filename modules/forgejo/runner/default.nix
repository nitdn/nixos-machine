# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

# Host side of the runner: a NixOS container sharing the host's nix-daemon and
# store, with a private network (see runner-network.nix) and the guest config
# from runner-guest.nix.
{ config, ... }:
let
  guest = config.flake.modules.nixos.forgejo-runner-guest;
in
{
  flake.modules.nixos.homelab =
    host:
    let
      secretsPath = "forgejo-runner/server/connections";
      # nspawn reads these as host root and hands them to the container as systemd credentials.
      forgejoTokenFile = host.config.sops.secrets."${secretsPath}/forgejo/token".path;
      codebergTokenFile = host.config.sops.secrets."${secretsPath}/codeberg/token".path;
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

      # Resource limits as shares of the 16 GiB host, so they follow the hardware.
      # MemoryHigh throttles and reclaims instead of killing; MemoryMax is the hard
      # stop for a runaway eval. Builds run in nix-daemon's cgroup, which also serves
      # the host's own rebuilds, so it only gets the soft limit.
      systemd.services."container@forgejo-runner".serviceConfig = {
        MemoryHigh = "60%";
        MemoryMax = "75%";
        TasksMax = 4096;
        CPUWeight = 50;
      };
      systemd.services.nix-daemon.serviceConfig.MemoryHigh = "60%";

      containers.forgejo-runner = {
        privateNetwork = true;
        # veth addressing is only plumbing so the private network has a route.
        # Services are always addressed by their MagicDNS name, never by these.
        # The runner only dials out, so nothing is published from the container:
        # port forwardings would DNAT host traffic into a container with no
        # listener and could shadow Caddy (443) or Garage (8443).
        hostAddress = "192.168.100.10";
        localAddress = "192.168.100.11";
        hostAddress6 = "fc00::1";
        localAddress6 = "fc00::2";

        autoStart = true;
        ephemeral = true;
        privateUsers = "pick"; # container root is an unprivileged uid on the host
        extraFlags = [
          "--load-credential=forgejo-runner-token:${forgejoTokenFile}"
          "--load-credential=codeberg-runner-token:${codebergTokenFile}"
        ];
        config = {
          imports = [ guest ];
          system.stateVersion = host.config.system.stateVersion;
          # This is also what jobs receive as GITHUB_SERVER_URL, so it must be
          # reachable from inside the runner container.
          services.forgejo-runner.instances.elysium_1.settings.server.connections.forgejo.url =
            host.config.services.forgejo.settings.server.ROOT_URL;
        };
      };
    };
}
