local config = require("user.config")
local tasks = require("user.obsidian.tasks")
local task_dates_conceal = require("user.obsidian.task_dates_conceal")
local task_dates_highlight = require("user.obsidian.task_dates_highlight")
local task_urgency = require("user.obsidian.task_urgency")

-- Set up the comment-style highlight for task dates on plugin load.
task_dates_highlight.setup()

local M = {
	"obsidian-nvim/obsidian.nvim",
	version = "*",
	ft = "markdown",
	cmd = { "Obsidian" },
	dev = true,
	dependencies = {
		-- "nvim-lua/plenary.nvim",
		"ibhagwan/fzf-lua",
	},
	opts = {
		legacy_commands = false,
		notes_subdir = "--- Inbox",
		note_id_func = function(title)
			-- return require("obsidian.builtin").title_id(title)
			return title
		end,
		cache = {
			enabled = true,
		},
		search = {
			sort_by = "frecency",
			sort_reversed = true,
		},
		workspaces = {
			{
				name = "Andrea",
				path = config.obsidian_workspace_path,
			},
		},
		completion = {
			min_chars = 0,
		},
		daily_notes = {
			folder = "work/dailies",
		},
		templates = {
			folder = "templates/defaults/neovim",
			date_format = "%Y-%m-%d",
			substitutions = {
				yesterday = function()
					local t = os.time() - 86400 -- Start from yesterday
					local day_of_week = os.date("%w", t)
					while day_of_week == "0" or day_of_week == "6" do
						t = t - 86400
						day_of_week = os.date("%w", t)
					end
					return os.date("%Y-%m-%d", t)
				end,
				tomorrow = function()
					local t = os.time() + 86400 -- Start from tomorrow
					local day_of_week = os.date("%w", t)
					while day_of_week == "0" or day_of_week == "6" do
						t = t + 86400
						day_of_week = os.date("%w", t)
					end
					return os.date("%Y-%m-%d", t)
				end,
				today_with_day_of_week = function()
					local t = os.time()
					return os.date("%Y-%m-%d, %A", t)
				end,
			},
		},
		ui = {
			enable = false,
		},
		picker = {
			name = "telescope.nvim",
			note_mappings = {
				new = "<C-x>",
				insert_link = "<C-l>",
			},
		},
		note = {
			template = "new note.md",
		},
	},
	keys = {
		{ "<leader>ob", "<cmd>Obsidian backlinks<cr>", "n", desc = "Obsidian - backlinks" },
		{ "<leader>oF", "<cmd>Obsidian follow_link<cr>", "n", desc = "Obsidian - follow link" },
		{ "<leader>on", "<cmd>Obsidian new<cr>", "n", desc = "Obsidian - new" },
		{ "<leader>oo", "<cmd>Obsidian quick_switch<cr>", "n", desc = "Obsidian - quick switch" },
		{ "<leader>os", "<cmd>Obsidian search<cr>", "n", desc = "Obsidian - search" },
		-- od -> obsidian daily
		{ "<leader>odd", "<cmd>Obsidian dailies<cr>", "n", desc = "Obsidian - dailies" },
		{ "<leader>odt", "<cmd>Obsidian today<cr>", "n", desc = "Obsidian - today" },
		{ "<leader>odw", "<cmd>Obsidian tomorrow<cr>", "n", desc = "Obsidian - tomorrow" },
		{ "<leader>ody", "<cmd>Obsidian yesterday<cr>", "n", desc = "Obsidian - yesterday" },
		{ "<leader>oT", "<cmd>Obsidian template<cr>", "n", desc = "Obsidian - template" },
		{ "<leader>oL", "<cmd>Obsidian link_new<cr>", mode = "v", desc = "Obsidian - new link" },
		{ "<leader>ol", "<cmd>Obsidian link<cr>", mode = "v", desc = "Obsidian - link" },
		{ "<leader>ofi", "<cmd>Obsidian find_incoming<cr>", mode = "n", desc = "Obsidian - find incoming links" },
		{ "<leader>ofo", "<cmd>Obsidian find_outgoing<cr>", mode = "n", desc = "Obsidian - find outgoing links" },
	},
}

return M
