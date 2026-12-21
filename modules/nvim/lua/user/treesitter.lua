-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

-- Parsers come from Nix (see default.nix); this only turns highlighting on.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "nu", "nix" },
  callback = function()
    vim.treesitter.start()
  end,
})
