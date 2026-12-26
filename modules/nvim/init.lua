-- SPDX-FileCopyrightText: 2026 Nitesh Kumar Debnath <nitkdnath@gmail.com>
--
-- SPDX-License-Identifier: GPL-3.0-or-later

-- Core editor config only. Plugin-bound config (lsp, treesitter, conform,
-- mini) lives in config/*.lua and is attached to specs in default.nix.
-- Specs run after this file, so the leader set here is in place for them.
require("user.options")
require("user.filetypes")
require("user.keymaps")
require("user.diagnostics")
