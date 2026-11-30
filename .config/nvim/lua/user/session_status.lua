-- Session progress for the statusline.
--
-- The taskdash plugin owns the rules and the state; this file only renders. A
-- one-second timer runs while a session is active and is stopped the moment it
-- ends, so an idle editor does no periodic work.
local M = {}

local timer = nil
local label = nil

-- Starts the tick only when something is running, and stops it otherwise, so the
-- timer's life matches the session's. Defined before `refresh`, which calls it.
local function sync_timer()
	if label and not timer then
		timer = vim.uv.new_timer()
		timer:start(1000, 1000, vim.schedule_wrap(M.component))
	elseif not label and timer then
		timer:stop()
		timer:close()
		timer = nil
	end
end

local function refresh()
	local ok, status = pcall(function()
		return require("taskdash").session_status()
	end)
	label = (ok and status) and status.label or nil
	sync_timer()
	if label then
		-- Redraw so the clock advances even while the cursor sits still.
		pcall(vim.cmd, "redrawstatus")
	end
	return label
end

function M.component()
	return refresh() or ""
end

function M.stop()
	if timer then
		timer:stop()
		timer:close()
		timer = nil
	end
end

vim.api.nvim_create_autocmd("VimLeavePre", {
	group = vim.api.nvim_create_augroup("user_taskdash_session", { clear = true }),
	callback = M.stop,
})

return M