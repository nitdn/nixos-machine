-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

-- Parsers come from Nix (see default.nix); this only turns highlighting on.
-- pcall: filetypes without an installed parser are silently skipped.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
