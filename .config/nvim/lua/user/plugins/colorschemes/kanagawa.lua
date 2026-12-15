local config = require("user.config")
local utils = require("user.utils")
local themer = require("user.themer")

local colorscheme = "kanagawa"

local M = {
	"rebelot/kanagawa.nvim",
	lazy = themer.lazy_load(colorscheme),
	priority = themer.priority_for(colorscheme),
	keys = themer.keys(colorscheme),
}

M.supported_variants = { "wave", "dragon", "lotus" }
M.default_variant = "wave"

M.colorscheme = function()
	return "kanagawa-" .. themer.variant(M)
end

M.config = function()
	if config.colorscheme ~= "kanagawa" then
		return false
	end

	vim.o.cursorline = true
	vim.o.cursorlineopt = "number"

	require("kanagawa").setup({
		undercurl = false, -- enable undercurls
		commentStyle = { italic = true },
		functionStyle = {},
		keywordStyle = { italic = false },
		statementStyle = { bold = true },
		typeStyle = {},
		variablebuiltinStyle = { italic = true },
		terminalColors = true,
		specialReturn = true, -- special highlight for the return keyword
		specialException = true, -- special highlight for exception handling keywords
		transparent = config.transparent, -- do not set background color
		dimInactive = config.dimInactive, -- dim inactive window `:h hl-NormalNC`
		globalStatus = true,
		theme = themer.variant(M), -- or "light" for the experimental light variant
		colors = {
			theme = {
				all = {
					ui = {
						-- bg_gutter = "none",
					},
				},
			},
		},
		overrides = function(colors)
			local theme = colors.theme
			local palette = colors.palette
			return {
				["@text.todo.checked.markdown"] = { bg = theme.ui.bg_p1, fg = palette.dragonGreen },
				["@text.todo.unchecked.markdown"] = { bg = theme.ui.bg_p1, fg = palette.peachRed },
				WinSeparator = { fg = theme.ui.special },
			}
		end,
	})

	vim.cmd("colorscheme " .. M.colorscheme())
end

return M
