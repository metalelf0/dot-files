local config = require("user.config")
local themer = require("user.themer")

local colorscheme = "mini"

local M = {
	"echasnovski/mini.nvim",
	lazy = themer.lazy_load(colorscheme),
	priority = themer.priority_for(colorscheme),
	keys = themer.keys(colorscheme),
}

-- mini.nvim ships 7 standalone colorschemes (not variants of one), each with a dark and a light
-- palette chosen by `vim.o.background`. Model the family as one Themer colorscheme "mini" whose
-- variant names the scheme and the mode: "<scheme>_<dark|light>". Keep the lists literal so
-- th-audit can parse them.
M.supported_variants = {
	"minischeme_dark",
	"minischeme_light",
	"miniautumn_dark",
	"miniautumn_light",
	"miniblue_dark",
	"miniblue_light",
	"minicyan_dark",
	"minicyan_light",
	"minispring_dark",
	"minispring_light",
	"minisummer_dark",
	"minisummer_light",
	"miniwinter_dark",
	"miniwinter_light",
}

M.dark_variants = {
	"minischeme_dark",
	"miniautumn_dark",
	"miniblue_dark",
	"minicyan_dark",
	"minispring_dark",
	"minisummer_dark",
	"miniwinter_dark",
}
M.light_variants = {
	"minischeme_light",
	"miniautumn_light",
	"miniblue_light",
	"minicyan_light",
	"minispring_light",
	"minisummer_light",
	"miniwinter_light",
}

M.default_variant = "minischeme_dark"
M.default_dark_variant = "minischeme_dark"
M.default_light_variant = "minischeme_light"

M.config = function()
	if config.colorscheme ~= colorscheme then
		return false
	end

	local variant = themer.variant(M)
	local scheme, mode = variant:match("^(.-)_(dark)$")
	if not mode then
		scheme, mode = variant:match("^(.-)_(light)$")
	end
	vim.o.background = mode
	vim.cmd.colorscheme(scheme)
end

return M
