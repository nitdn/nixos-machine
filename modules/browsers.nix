# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

{
  inputs,
  lib,
  ...
}:
let
  extension = shortId: guid: {
    name = guid;
    value = {
      install_url = "https://addons.mozilla.org/en-US/firefox/downloads/latest/${shortId}/latest.xpi";
      installation_mode = "normal_installed";
    };
  };

  prefs = {
    # Check these out at about:config
    "extensions.autoDisableScopes" = 0;
    "extensions.pocket.enabled" = false;
    "zen.widget.linux.transparency" = true;
    # ...
  };

  extensions = [
    # To add additional extensions, find it on addons.mozilla.org, find
    # the short ID in the url (like https://addons.mozilla.org/en-US/firefox/addon/!SHORT_ID!/)
    # Then go to https://addons.mozilla.org/api/v5/addons/addon/!SHORT_ID!/ to get the guid
    (extension "ublock-origin" "uBlock0@raymondhill.net")
    # ...
  ];
  extraPolicies = {
    DisableTelemetry = true;

    Preferences =
      prefs
      |> lib.mapAttrs (
        _: Value: {
          inherit Value;
          Status = "locked";
        }
      );
    ExtensionSettings = builtins.listToAttrs extensions;

    ClearOnShutdown.Exceptions = [
      "http://10.0.0.1"
      "http://10.1.0.1"
      "http://10.1.0.2"
      "https://claude.ai" # ironic
      "https://cloudflare.com"
      "https://codeberg.org"
      "https://curlew-rankine.ts.net"
      "https://duckduckgo.com"
      "https://github.com"
      "https://google.com"
      "https://nixos.org"
      "https://tailscale.com"
      "https://tangled.org"
      "https://web.whatsapp.com"
      "https://youtube.com"
    ];

    SearchEngines = {
      Default = "ddg";
      Add = [
        {
          Name = "nixpkgs packages";
          URLTemplate = "https://search.nixos.org/packages?query={searchTerms}";
          IconURL = "https://wiki.nixos.org/favicon.ico";
          Alias = "@np";
        }
        {
          Name = "NixOS options";
          URLTemplate = "https://search.nixos.org/options?query={searchTerms}";
          IconURL = "https://wiki.nixos.org/favicon.ico";
          Alias = "@no";
        }
        {
          Name = "NixOS Wiki";
          URLTemplate = "https://wiki.nixos.org/w/index.php?search={searchTerms}";
          IconURL = "https://wiki.nixos.org/favicon.ico";
          Alias = "@nw";
        }
        {
          Name = "noogle";
          URLTemplate = "https://noogle.dev/q?term={searchTerms}";
          IconURL = "https://noogle.dev/favicon.ico";
          Alias = "@ng";
        }
        {
          Name = "Tailscale services";
          URLTemplate = "http://go/ts/{searchTerms}";
          IconURL = "https://ts.net/favicon.ico";
          Alias = "@ts";
        }
        {
          Name = "golinks (Tailscale shortener)";
          URLTemplate = "http://go/{searchTerms}";
          IconURL = "http://go/.static/favicon.svg";
          Alias = "@go";
        }
      ];
    };
  };

in
{
  perSystem = { pkgs, ... }: {
    packages.librewolf-pc = pkgs.librewolf.override {
      inherit extraPolicies;
    };
  };
  flake.modules.nixos.pc =
    { pkgs, config, ... }:
    let

      nativeMessagingHosts = [
        config.wrappers.noctalia-v5.wrapper
        pkgs.keepassxc
      ];
    in
    {
      environment.systemPackages = [
        (pkgs.librewolf.override {
          inherit extraPolicies nativeMessagingHosts;
        })
        inputs.helium-browser.packages.${config.nixpkgs.hostPlatform.system}.default
      ];
    };
}
