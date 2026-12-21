-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

vim.keymap.set({ "n", "x" }, "<leader>f", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })

-- LSP group (<leader>l)
-- Alias Neovim's built-in gr* defaults (remap = true so they resolve)
local builtin = {
  { "a", "gra", "Code action",          { "n", "x" } },
  { "r", "grn", "Rename symbol" },
  { "R", "grr", "References" },
  { "i", "gri", "Go to implementation" },
  { "t", "grt", "Go to type definition" },
}
for _, m in ipairs(builtin) do
  vim.keymap.set(m[4] or "n", "<leader>l" .. m[1], m[2], { remap = true, desc = m[3] })
end

-- No built-in default for these
vim.keymap.set("n", "<leader>lS", vim.lsp.buf.document_symbol, { desc = "Document symbols" })
vim.keymap.set("n", "<leader>lh", vim.lsp.buf.hover, { desc = "Hover docs" })
vim.keymap.set("n", "<leader>ls", vim.lsp.buf.signature_help, { desc = "Signature help" })
vim.keymap.set("n", "<leader>ld", vim.lsp.buf.definition, { desc = "Go to definition" })
vim.keymap.set("n", "<leader>lD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
vim.keymap.set({ "n", "x" }, "<leader>lf", function()
  require("conform").format({ async = true, lsp_format = "fallback" })
end, { desc = "Format buffer" })
vim.keymap.set("n", "<leader>ll", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP health" })
