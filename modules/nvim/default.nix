# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
_: {
  flake.wrappers.nvim-baseline =
    {
      wlib,
      config,
      pkgs,
      lib,
      ...
    }:
    {
      imports = [ wlib.wrapperModules.neovim ];
      specs.general = with pkgs.vimPlugins; [
        # plugins which are loaded at startup ...
        nvim-lspconfig # ships ready-made configs for each server
        mini-nvim
        conform-nvim # formatter runner (nufmt etc.)
        (nvim-treesitter.withPlugins (p: [
          p.nu
          p.nix
          p.json
          p.toml
          p.yaml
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
      runtimePkgs = with pkgs; [
        # language servers; these go on nvim's PATH only
        lua-language-server
        nixd
        nixfmt
        nushell # provides `nu --lsp`
        nufmt
        vscode-langservers-extracted # jsonls
        taplo # toml
        yaml-language-server
        stylua # lua, incl. lua injected in nix
        shfmt # bash, incl. writeShellScript bodies
        tinymist # typst language server
        typstyle # typst formatter
        # lsps, formatters, etc...
      ];
      envDefault = {
        NIX_CONFIG = "extra-experimental-features = pipe-operators";
      };
      settings.config_directory = ./.; # or lib.generators.mkLuaInline "vim.fn.stdpath('config')";
    };
  flake.modules.nixos.pc = _: { wrappers.nvim-baseline.enable = true; };
}
