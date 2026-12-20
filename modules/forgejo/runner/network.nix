# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

# Network policy for the runner container: NAT out, no LAN.
# The container's source address is never 127.0.0.1, so host services bound to
# localhost are unreachable from it without any extra input rules.
_: {
  flake.modules.nixos.homelab =
    { config, ... }:
    let
      # The host-side veth is "ve-<container name>" cut to 15 characters
      # ("ve-forgejo-runn"; the full name is only an altname, which nftables
      # does not match), so rules select it by prefix.
      runnerIf = "ve-forgejo-*";
      tailscale0 = config.services.tailscale.interfaceName;
    in
    {
      networking.nat = {
        enable = true;
        # Use "ve-*" when using nftables instead of iptables
        internalInterfaces = [ "ve-*" ];
        externalInterface = "enp0*";
        enableIPv6 = true;
      };

      networking.nftables.tables = {
        # NAT above only masquerades out of the external interface. Tailnet
        # traffic leaves through tailscale0 and needs its own masquerade, or
        # replies never come back (this also breaks MagicDNS at 100.100.100.100).
        forgejo-runner-nat = {
          family = "inet";
          content = ''
            chain post {
              type nat hook postrouting priority srcnat; policy accept;
              iifname "${runnerIf}" oifname "${tailscale0}" masquerade comment "forgejo-runner to tailnet"
            }
          '';
        };

        # Internet and tailnet are fine, the local network is not.
        # Tailscale's 100.64.0.0/10 is deliberately not listed.
        forgejo-runner-egress = {
          family = "inet";
          content = ''
            chain forward {
              type filter hook forward priority filter - 1; policy accept;
              iifname "${runnerIf}" ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16 } reject comment "forgejo-runner: no LAN"
            }
          '';
        };
      };

      # Only needed if forward filtering is ever enabled.
      networking.firewall.extraForwardRules = ''
        iifname "${runnerIf}" oifname "${tailscale0}" accept comment "forgejo-runner tailnet"
      '';

      # Caddy's 8443 is not open globally; open it for the runner veth only.
      networking.firewall.interfaces."${runnerIf}".allowedTCPPorts = [ 8443 ];
    };
}
