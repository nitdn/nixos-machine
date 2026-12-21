# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
_: {
  flake.wrappers.nvim-baseline =
    {
      wlib,
      pkgs,
      ...
    }:
    {
      imports = [ wlib.wrapperModules.neovim ];
      specs.general = with pkgs.vimPlugins; [
        # plugins which are loaded at startup ...
        nvim-lspconfig # ships ready-made configs for each server
        mini-nvim
        (nvim-treesitter.withPlugins (p: [
          p.nu
          p.nix
        ])) # nushell parser + queries
      ];
      specs.lazy = {
        lazy = true;
        data = with pkgs.vimPlugins; [
          # plugins which are not loaded until you vim.cmd.packadd them ...
        ];
      };
      info = {
        values = "for lua";
        which = "will be placed in the generated info plugin for access";
      };
      envDefault = {
        NIX_CONFIG = "extra-experimental-features = pipe-operators";
      };
      runtimePkgs = with pkgs; [
        # language servers; these go on nvim's PATH only
        lua-language-server
        nixd
        nixfmt
        # lsps, formatters, etc...
      ];
      settings.config_directory = ./.; # or lib.generators.mkLuaInline "vim.fn.stdpath('config')";
    };
  flake.modules.nixos.pc = _: { wrappers.nvim-baseline.enable = true; };
}
