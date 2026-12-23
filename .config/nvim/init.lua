---@diagnostic disable: undefined-global
vim.loader.enable()

-- If nvim is launched with a single directory argument (`nvim .`), cd into it
-- and clear the arglist BEFORE plugins load, so directory-hijacking file
-- explorers (e.g. oil.nvim) never see it. Session loading then runs on an
-- empty arglist from VimEnter.
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
	vim.cmd("cd " .. vim.fn.fnameescape(vim.fn.argv(0)))
	vim.cmd("silent! %argdelete")
end

require("user.options")
require("user.edgee-setup")
require("user.keymaps")
require("user.multicursor_native")
require("user.lazy")
require("user.utils")
require("user.colorscheme_utils")
require("user.neovide")
require("user.autocommands")
require("user.digraphs")
require("user.ui2")
require("user.recol")
require("user.converters.csv_to_json")
require("user.pele")
require("user.markdown_utils")
-- require("user.statusline")
-- vim.opt.statusline = "%!v:lua.require'user.statusline'.render()"

vim.cmd([[ packadd cfilter ]])
local config = require("user.config")

if config.keymapper == "which-key" then
	local which_key = require("which-key")
	local mappings = {
		{ "<leader>A", group = "AI", nowait = true, remap = false },
		{ "<leader>Ao", group = "AI - Opencode", nowait = true, remap = false },
		{ "<leader>P", group = "Projects", nowait = true, remap = false },
		{ "<leader>b", group = "Buffers", nowait = true, remap = false },
		{ "<leader>bc", group = "Close", nowait = true, remap = false },
		{ "<leader>c", group = "Cursors", nowait = true, remap = false },
		{ "<leader>g", group = "Git", nowait = true, remap = false },
		{ "<leader>gh", group = "Git - Helpers", nowait = true, remap = false },
		{ "<leader>gl", group = "Git - Log", nowait = true, remap = false },
		{ "<leader>go", group = "Git - PRs", nowait = true, remap = false },
		{ "<leader>gu", group = "Git - Utils", nowait = true, remap = false },
		{ "<leader>h", group = "Helpers", nowait = true, remap = false },
		{ "<leader>i", group = "Insert", nowait = true, remap = false },
		{ "<leader>j", group = "Test / join", nowait = true, remap = false },
		{ "<leader>l", group = "LSP", nowait = true, remap = false },
		{ "<leader>o", group = "Obsidian", nowait = true, remap = false },
		{ "<leader>od", group = "Obsidian - dailies", nowait = true, remap = false },
		{ "<leader>r", group = "Refactorings", nowait = true, remap = false },
		{ "<leader>s", group = "Search", nowait = true, remap = false },
		{ "<leader>t", group = "Tasks", nowait = true, remap = false },
		{ "<leader>z", group = "Terminal", nowait = true, remap = false },
		{ "<leader>u", group = "UI", nowait = true, remap = false },
		{ "<leader>uc", group = "Colors", nowait = true, remap = false },
		{ "<leader>ud", group = "Diagnostics", nowait = true, remap = false },
	}
	which_key.add(mappings)
end

if not vim.g.colors_name and config.colorscheme ~= "default" then
	-- The theme key in `user.config` is the Themer spec name, not always a colorscheme name
	-- (`mini` applies `minischeme`, `koda` applies `koda-<variant>`). Let the spec apply itself
	-- when it exists; fall back to a plain `:colorscheme` otherwise.
	local spec = package.loaded["user.plugins.colorschemes." .. config.colorscheme]
	if type(spec) == "table" and type(spec.config) == "function" then
		spec.config()
	else
		vim.cmd.colorscheme(config.colorscheme)
	end
	if config.colorscheme == "macro" then
		vim.cmd([[ hi @variable.member.ruby gui='bold' ]]) -- bolder @variables
	end
end

if config.terminal_plugin == "snacks" then
	vim.g["test#custom_strategies"] = {
		snacks = function(cmd)
			require("user.snacks-vim-test-strategy").run(cmd)
		end,
	}

	vim.g["test#strategy"] = "snacks"
end

-- FIX: this is a custom fix to avoid LSP highlighting comments and
-- interfering with Treesitter comment highlighting
-- See https://github.com/stsewd/tree-sitter-comment/issues/22?reload=1
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		vim.api.nvim_set_hl(0, "@lsp.type.comment", {})
	end,
})

vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>U", require("undotree").open)

vim.opt.runtimepath:append("~/Documents/codice_elf0/neovim-to-minimal-theme")
require("neovim-to-minimal-theme").setup({
	vault_presets_dir = "~/iCloud-Obsidian/minimal-themes",
})
