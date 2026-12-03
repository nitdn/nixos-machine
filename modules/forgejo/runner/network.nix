# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

# Network policy for the runner container: NAT out, no LAN, only Caddy on the host.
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
        externalInterface = "bond0";
        # Lazy IPv6 connectivity for the container
        enableIPv6 = true;
      };

      networking.nftables.tables = {
        # NAT above only masquerades out of bond0. Tailnet traffic leaves through
        # tailscale0, and without this the container's private source address goes
        # onto the tailnet un-NATed, so replies never come back (this also breaks
        # MagicDNS at 100.100.100.100).
        forgejo-runner-nat = {
          family = "inet";
          content = ''
            chain post {
              type nat hook postrouting priority srcnat; policy accept;
              iifname "${runnerIf}" oifname "${tailscale0}" masquerade comment "forgejo-runner to tailnet"
            }
          '';
        };

        # Jobs may use the internet and the tailnet but not the local network:
        # no router admin pages, printers, or other LAN hosts. Tailscale's
        # 100.64.0.0/10 is deliberately not listed. Runs before the firewall's
        # own forward chain, so it holds whether or not filterForward is on.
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

      # Tailnet traffic is routed through the host to tailscale0, so it hits
      # the forward hook instead of the input hook. Forward filtering is off
      # today, but keep the rule so enabling it later cannot lock the runner
      # out of MagicDNS or the services it resolves.
      networking.firewall.extraForwardRules = ''
        iifname "${runnerIf}" oifname "${tailscale0}" accept comment "forgejo-runner tailnet"
      '';

      # The runner may only reach the host's own Caddy listeners. Everything else
      # the host listens on (sshd, Forgejo's :3000, Garage, DNS admin UI, ...) is
      # rejected. This has to run before the firewall's input chain: extraInputRules
      # is evaluated after the allowed-ports list, so a reject there never sees
      # ports that are open on all interfaces (sshd on :22). ICMP stays open so
      # IPv6 neighbour discovery on the veth keeps working. Tailnet services are
      # reached by forwarding through tailscale0, not through these rules.
      networking.nftables.tables.forgejo-runner-input = {
        family = "inet";
        content = ''
          chain input {
            type filter hook input priority filter - 1; policy accept;
            iifname "${runnerIf}" ct state established,related accept
            iifname "${runnerIf}" meta l4proto { icmp, ipv6-icmp } accept
            iifname "${runnerIf}" tcp dport { 443, 8443 } accept
            iifname "${runnerIf}" reject comment "forgejo-runner: nothing else on the host"
          }
        '';
      };
      # 8443 is not open on the firewall's own interfaces; the table above lets it
      # through its hook, and this lets it through the firewall's.
      networking.firewall.extraInputRules = ''
        iifname "${runnerIf}" tcp dport 8443 accept comment "forgejo-runner to caddy"
      '';
    };
}
