# SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
#
# SPDX-License-Identifier: GPL-3.0-or-later
{ withSystem, ... }: {
  flake.wrappers.nvim-baseline =
    {
      wlib,
      pkgs,
      ...
    }:
    {
      imports = [ wlib.wrapperModules.neovim ];
      # One spec per concern: the plugin(s) in `data`, their Lua in `config`.
      # Specs run after init.lua unless `before = [ "INIT_MAIN" ]` is set;
      # `name` + `after`/`before` order specs relative to each other.
      package = withSystem pkgs.stdenv.hostPlatform.system ({ pkgsUnstable, ... }: pkgsUnstable.neovim);
      specs = {
        lsp = {
          data = [ pkgs.vimPlugins.nvim-lspconfig ]; # ships ready-made configs for each server
          config = builtins.readFile ./config/lsp.lua;
        };

        treesitter = {
          data = [
            (pkgs.vimPlugins.nvim-treesitter.withPlugins (p: [
              p.nu
              p.nix
              p.json
              p.toml
              p.yaml
              p.typst
            ]))
          ];
          config = builtins.readFile ./config/treesitter.lua;
        };

        # named so that extensions (e.g. an ocaml devshell) can run `after` it
        conform = {
          name = "conform";
          data = [ pkgs.vimPlugins.conform-nvim ];
          config = builtins.readFile ./config/format.lua;
        };

        mini = {
          data = [ pkgs.vimPlugins.mini-nvim ];
          config = builtins.readFile ./config/mini.lua;
        };

        lazy = {
          lazy = true;
          data = with pkgs.vimPlugins; [
            # plugins which are not loaded until you vim.cmd.packadd them ...
          ];
        };
        load_local = {
          enable = false;
          data = [ pkgs.vimPlugins.base16-nvim ];
          config = /* lua */ ''
            local dev = vim.fn.stdpath("config") -- must contain lua/
            if vim.uv.fs_stat(dev) then
              vim.opt.rtp:prepend(dev)
              local init = dev .. "/init.lua"
              if vim.uv.fs_stat(init) then
                dofile(init)
              end
            end
          '';
        };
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
        tree-sitter
        # lsps, formatters, etc...
      ];
      envDefault = {
        NIX_CONFIG = "extra-experimental-features = pipe-operators";
      };
      settings.config_directory = ./.; # or lib.generators.mkLuaInline "vim.fn.stdpath('config')";
    };
  flake.modules.nixos.pc = _: {
    wrappers.nvim-baseline.enable = true;
    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };

  };
}
