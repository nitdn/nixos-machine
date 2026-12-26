-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file("", true),
      },
    },
  },
})

vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  root_markers = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = {
        expr = "import <nixpkgs> { }",
      },
      formatting = {
        command = { "nixfmt" },
      },
      options = {
        nixos = {
          expr = '(builtins.getFlake "' ..
              vim.fn.getcwd() .. '").nixosConfigurations.tjmaxxer.options',
        },
        flake_parts = {
          expr = '(builtins.getFlake "' .. vim.fn.getcwd() .. '").debug.options',
        },
        -- For a `perSystem` flake-parts option:
        flake_parts2 = {
          expr = '(builtins.getFlake "' .. vim.fn.getcwd() .. '").currentSystem.options',
        },
      },
    },
  },
})

vim.lsp.enable({ "lua_ls", "nixd", "nushell", "jsonls", "taplo", "yamlls", "tinymist" })
