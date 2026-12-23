return {
	"barrettruth/diffs.nvim",
	config = function()
		vim.g.diffs = {
			integrations = { "fugitive", "neogit", "neojj", "gitsigns", "telescope" },
		}

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "diff",
			callback = function(event)
				require("diffs").attach(event.buf)
			end,
		})

		vim.cmd("set diffopt+=inline:word")
	end,
}
