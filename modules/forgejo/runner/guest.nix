# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

# What runs inside the runner container: one runner instance per server, so each
# gets its own DynamicUser, HOME and token, and a job from one server cannot read
# the other's state or caches. Host-specific values (state version, the Forgejo
# URL) are supplied by runner.nix.
{ inputs, ... }:
{
  flake.modules.nixos.forgejo-runner-guest =
    { pkgs, ... }:
    let
      inherit (pkgs.stdenv.hostPlatform) system;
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
    in
    {
      # Tailscale runs on the host. These are Tailscale's fixed MagicDNS
      # resolver addresses (not per-service IPs); the host forwards the
      # queries to tailscaled, which also resolves non-tailnet names.
      networking.nameservers = [
        "100.100.100.100"
        "fd7a:115c:a1e0::53"
      ];
      networking.search = [ "curlew-rankine.ts.net" ];
      nix.settings.extra-experimental-features = [
        "nix-command"
        "flakes"
        "pipe-operators"
      ];

      services.forgejo-runner.instances = {
        elysium_1 = {
          enable = true;
          secrets.server.connections.forgejo.token_url = "/run/credentials/@system/forgejo-runner-token";
          settings.server.connections.forgejo.uuid = "c967ec14-16bb-4a75-86d1-ac10f5c267ec";
          settings.runner.labels = [ "nixos:host" ];
          inherit hostPackages;
        };
        codeberg_1 = {
          enable = true;
          secrets.server.connections.codeberg.token_url = "/run/credentials/@system/codeberg-runner-token";
          settings.server.connections.codeberg = {
            url = "https://codeberg.org/";
            uuid = "ed876984-3a61-4c6b-8ef4-a1e2e752e92a";
          };
          settings.runner.labels = [ "nixos:host" ];
          inherit hostPackages;
        };
      };
    };
}
