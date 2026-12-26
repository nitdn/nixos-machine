-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

-- External formatters, run through conform.nvim. Filetypes not listed here
-- fall back to the LSP formatter (see lsp_format in keymaps.lua).
require("conform").setup({
  formatters_by_ft = {
    nu = { "nufmt" },
    -- "injected" formats embedded code (e.g. lua inside nix strings) using
    -- the formatter registered below for the embedded language.
    nix = { "nixfmt", "injected" },
    lua = { "stylua" },
    bash = { "shfmt" },
    sh = { "shfmt" },
    typst = { "typstyle" },
  },
})
