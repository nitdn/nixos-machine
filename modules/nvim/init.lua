-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

-- Order matters: options sets the leader, which keymaps and mini rely on.
require("user.options")
require("user.lsp")
require("user.treesitter")
require("user.format")
require("user.filetypes")
require("user.mini")
require("user.keymaps")
require("user.diagnostics")

