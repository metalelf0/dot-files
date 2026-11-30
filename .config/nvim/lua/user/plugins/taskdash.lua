local config = require("user.config")

return {
	"metalelf0/taskdash.nvim",
	dev = true,
	name = "taskdash.nvim",
	-- Load every session: setup publishes the vault and this editor's socket for
	-- the out-of-process reminder runner, so a plugin that loads only on its first
	-- key or command would leave both stale.
	event = "VeryLazy",
	opts = {
		vault_dir = config.obsidian_workspace_path,
		excluded_words = { "Check daily note", "Review pending tasks", "Read yesterday daily" },
		excluded_paths = { "Academy" },
		on_render = function(bufnr, locations)
			require("user.obsidian.task_urgency").apply_taskdash(bufnr, locations)
		end,
		urgency_score = function(task)
			return require("user.obsidian.task_urgency").calculate_urgency(task.raw)
		end,
	},
	cmd = {
		"Taskdash",
		"TaskdashFloat",
		"TaskdashDebug",
		"TaskdashSetup",
		"TaskdashClearPastReminders",
	},
	keys = {
		{
			"<leader>T",
			function()
				require("taskdash").dashboard({ mode = "float" })
			end,
			desc = "Taskdash: Toggle dashboard (float)",
		},

		-- Global: start or stop timing a task. Only one session runs, so this
		-- stops whatever is running and otherwise starts on the task at the cursor.
		{
			"<leader>mT",
			function()
				require("taskdash").toggle_session()
			end,
			desc = "Taskdash: Start/stop work session",
		},

		-- Global: open dashboard
		{
			"<leader>otD",
			function()
				require("taskdash").dashboard()
			end,
			desc = "Taskdash: Toggle dashboard",
		},

		-- Dashboard-local (ft = taskdash)
		{
			"<CR>",
			function()
				require("taskdash").open_at_cursor()
			end,
			desc = "Taskdash: Open task",
			ft = "taskdash",
		},
		{
			"q",
			function()
				require("taskdash").quit_dashboard()
			end,
			desc = "Taskdash: Quit",
			ft = "taskdash",
		},
		{
			"?",
			function()
				require("taskdash").show_help()
			end,
			desc = "Taskdash: Help",
			ft = "taskdash",
		},
		{
			"gr",
			function()
				require("taskdash").reload_dashboard()
			end,
			desc = "Taskdash: Reload",
			ft = "taskdash",
		},
		{
			"R",
			function()
				require("taskdash").reload_dashboard()
			end,
			desc = "Taskdash: Reload",
			ft = "taskdash",
		},

		{
			"<Tab>",
			function()
				require("taskdash").cycle_view()
			end,
			desc = "Taskdash: Cycle views",
			ft = "taskdash",
		},
		{
			"tw",
			function()
				require("taskdash").toggle_filter_words()
			end,
			desc = "Taskdash: Toggle word filter",
			ft = "taskdash",
		},
		{
			"tp",
			function()
				require("taskdash").toggle_filter_paths()
			end,
			desc = "Taskdash: Toggle path filter",
			ft = "taskdash",
		},

		{
			"gd",
			function()
				require("taskdash").mark_done_at_cursor()
			end,
			desc = "Taskdash: Mark Done",
			ft = "taskdash",
		},
		{
			"gs",
			function()
				require("taskdash").mark_started_at_cursor()
			end,
			desc = "Taskdash: Mark Started",
			ft = "taskdash",
		},
		{
			"gx",
			function()
				require("taskdash").mark_canceled_at_cursor()
			end,
			desc = "Taskdash: Mark Canceled",
			ft = "taskdash",
		},

		{
			"sd",
			function()
				require("taskdash").set_due_date_at_cursor()
			end,
			desc = "Taskdash: Set due date (📅)",
			ft = "taskdash",
		},
		{
			"ss",
			function()
				require("taskdash").set_start_date_at_cursor()
			end,
			desc = "Taskdash: Set start date (🛫)",
			ft = "taskdash",
		},
		{
			"sc",
			function()
				require("taskdash").set_cancel_date_at_cursor()
			end,
			desc = "Taskdash: Set cancellation (❌)",
			ft = "taskdash",
		},
		{
			"sx",
			function()
				require("taskdash").set_done_date_at_cursor()
			end,
			desc = "Taskdash: Set completion (✅)",
			ft = "taskdash",
		},
		{
			"st",
			function()
				require("taskdash").set_time_at_cursor()
			end,
			desc = "Taskdash: Set time of day (⏰)",
			ft = "taskdash",
		},
		-- Dashboard-local: start or stop a work session on the row.
		{
			"gt",
			function()
				require("taskdash").toggle_session()
			end,
			desc = "Taskdash: Start/stop work session",
			ft = "taskdash",
		},
		{
			"sC",
			function()
				require("taskdash").clear_past_reminders()
			end,
			desc = "Taskdash: Clear past reminders (⏰)",
			ft = "taskdash",
		},

		-- Markdown-local (ft = markdown)
		{
			"<leader>md",
			function()
				require("taskdash").md_set_due_date()
			end,
			desc = "Taskdash: Set due date (📅)",
			ft = "markdown",
		},
		{
			"<leader>ms",
			function()
				require("taskdash").md_set_start_date()
			end,
			desc = "Taskdash: Set start date (🛫)",
			ft = "markdown",
		},
		{
			"<leader>mc",
			function()
				require("taskdash").md_set_cancel_date()
			end,
			desc = "Taskdash: Set cancellation (❌)",
			ft = "markdown",
		},
		{
			"<leader>mx",
			function()
				require("taskdash").md_set_done_date()
			end,
			desc = "Taskdash: Set completion (✅)",
			ft = "markdown",
		},
		{
			"<leader>mt",
			function()
				require("taskdash").md_set_time()
			end,
			desc = "Taskdash: Set time of day (⏰)",
			ft = "markdown",
		},
	},
}
