# SPDX-FileCopyrightText: 2025 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later

_: {
  flake.modules.nixos.pc =
    { pkgs, ... }:
    {
      # List packages installed in system profile. To search, run:
      # $ nix search wget
      environment.systemPackages = [
        #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
        #  wget
        pkgs.btop
        pkgs.dust
        pkgs.dix
        pkgs.git
        pkgs.gparted
        pkgs.imv
        pkgs.ldns # drill
        pkgs.nvme-cli
        pkgs.openssl
        pkgs.pwgen
        pkgs.ripgrep
        pkgs.trash-cli
        (pkgs.writeShellApplication {
          name = "ns";
          runtimeInputs = with pkgs; [
            fzf
            nix-search-tv
          ];
          text = ''exec "${pkgs.nix-search-tv.src}/nixpkgs.sh" "$@"'';
        })
      ];
      # Required for bashInteractive; its gonna be bash anyway
      programs.bash.enable = true;
      programs.zoxide = {
        enable = true;
      };
      programs.yazi = {
        enable = true;

        settings.yazi = {
          manager = {
            show_hidden = true;
          };
          preview = {
            max_width = 1000;
            max_height = 1000;
          };
        };
      };
    };
}
