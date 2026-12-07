local M = {}

local function ends_field_at(text, position)
	local character = text:sub(position, position)
	return character == "" or character == "," or character == "\n" or character == "\r"
end

local function parse_csv(text)
	local rows = { {} }
	local field = {}
	local quoted = false
	local quote_line = 1
	local line = 1
	local index = 1

	local function add_field()
		table.insert(rows[#rows], table.concat(field))
		field = {}
	end

	while index <= #text do
		local character = text:sub(index, index)

		if quoted then
			local following = text:sub(index + 1, index + 1)
			local after = text:sub(index + 2, index + 2)
			local doubled_quote = following == '"' and after == '"' and not ends_field_at(text, index + 3)

			if character == "\\" and doubled_quote then
				-- \"" is a backslash followed by an RFC doubled quote: keep the backslash.
				table.insert(field, character)
			elseif character == "\\" and (following == '"' or following == "\\") then
				-- Backslash escape inside a quoted field: keep it for interpret_field.
				table.insert(field, character .. following)
				index = index + 1
			elseif character == '"' and text:sub(index + 1, index + 1) == '"' then
				table.insert(field, '"')
				index = index + 1
			elseif character == '"' then
				quoted = false
			else
				if character == "\n" then
					line = line + 1
				end
				table.insert(field, character)
			end
		elseif character == '"' and #field == 0 then
			quoted = true
			quote_line = line
		elseif character == "," then
			add_field()
		elseif character == "\n" then
			add_field()
			table.insert(rows, {})
			line = line + 1
		elseif character ~= "\r" then
			table.insert(field, character)
		end

		index = index + 1
	end

	if quoted then
		error(("unclosed quoted field starting at line %d"):format(quote_line), 0)
	end

	add_field()
	if #rows[#rows] == 1 and rows[#rows][1] == "" and text:sub(-1) == "\n" then
		table.remove(rows)
	end

	return rows
end

local function encode_value(value, depth)
	if type(value) ~= "table" or value == vim.NIL then
		return vim.json.encode(value)
	end

	local pad = ("  "):rep(depth + 1)
	local close = ("  "):rep(depth)
	local parts = {}

	if vim.islist(value) and #value > 0 then
		for _, item in ipairs(value) do
			table.insert(parts, pad .. encode_value(item, depth + 1))
		end
		return "[\n" .. table.concat(parts, ",\n") .. "\n" .. close .. "]"
	end

	local keys = vim.tbl_keys(value)
	if #keys == 0 then
		return getmetatable(value) == nil and "[]" or "{}"
	end

	table.sort(keys)
	for _, key in ipairs(keys) do
		table.insert(parts, ("%s%s: %s"):format(pad, vim.json.encode(key), encode_value(value[key], depth + 1)))
	end
	return "{\n" .. table.concat(parts, ",\n") .. "\n" .. close .. "}"
end

-- Turns a field holding (possibly backslash-escaped) JSON into a value: removes
-- one level of JSON string escaping (\" -> ", \\ -> \, \n -> newline), then
-- embeds the result as structured JSON when it is an object or array. Anything
-- else stays a plain string. Only fields containing \\" are unescaped, so plain
-- backslashes (Windows paths like C:\\temp) are left alone.
local function interpret_field(field)
	local text = field

	if field:find('\\"', 1, true) then
		local ok, unescaped = pcall(vim.json.decode, '"' .. field .. '"')
		if ok and type(unescaped) == "string" then
			text = unescaped
		end
	end

	if text:match("^%s*[%[{]") then
		local ok, decoded = pcall(vim.json.decode, text)
		if ok and type(decoded) == "table" then
			return decoded
		end
	end

	return text
end

local function encode_pretty(records, headers)
	if #records == 0 then
		return "[]"
	end

	local keys = {}
	for column, header in ipairs(headers) do
		keys[column] = vim.json.encode(header)
	end

	local objects = {}
	for _, row in ipairs(records) do
		local fields = {}
		for column, key in ipairs(keys) do
			table.insert(fields, ("    %s: %s"):format(key, encode_value(interpret_field(row[column]), 2)))
		end
		table.insert(objects, "  {\n" .. table.concat(fields, ",\n") .. "\n  }")
	end

	return "[\n" .. table.concat(objects, ",\n") .. "\n]"
end

-- Returns the CSV text (header row first) and the buffer line of the first
-- data row. A selection that does not
-- start on line 1 borrows its headers from line 1 of the buffer.
local function source_text(opts)
	local buffer = 0

	if opts.range == 0 then
		local lines = vim.api.nvim_buf_get_lines(buffer, 0, -1, false)
		local all = table.concat(lines, "\n")
		if all:match("^%s*$") then
			return nil, "buffer is empty"
		end
		return all, 2
	end

	local lines = vim.api.nvim_buf_get_lines(buffer, opts.line1 - 1, opts.line2, false)
	local start_pos = vim.fn.getpos("'<")
	local end_pos = vim.fn.getpos("'>")
	local from_visual = start_pos[2] == opts.line1 and end_pos[2] == opts.line2

	if from_visual and #lines > 0 then
		lines[#lines] = lines[#lines]:sub(1, end_pos[3])
		lines[1] = lines[1]:sub(start_pos[3])
	end

	local selected = table.concat(lines, "\n")
	if selected:match("^%s*$") then
		return nil, "selection is empty"
	end

	if opts.line1 > 1 then
		local header = vim.api.nvim_buf_get_lines(buffer, 0, 1, false)[1]
		return header .. "\n" .. selected, opts.line1
	end

	return selected, 2
end

local function fail(message)
	vim.notify("CsvToJson: " .. message, vim.log.levels.ERROR)
end

function M.csv_to_json(opts)
	opts = opts or { range = 0 }
	local text, first_data_line = source_text(opts)
	if text then
		text = text:gsub("^\239\187\191", "")
	end

	if not text then
		return fail(first_data_line)
	end

	local parsed, rows = pcall(parse_csv, text)
	if not parsed then
		return fail((tostring(rows):gsub("^.-:%d+: ", "")))
	end

	local headers = table.remove(rows, 1)
	local seen = {}
	for column, header in ipairs(headers) do
		if header == "" then
			return fail(("header column %d is empty"):format(column))
		end
		if seen[header] then
			return fail(("duplicate header %q (columns %d and %d)"):format(header, seen[header], column))
		end
		seen[header] = column
	end

	for row_index, row in ipairs(rows) do
		if #row ~= #headers then
			return fail(
				("line %d has %d fields; expected %d"):format(first_data_line + row_index - 1, #row, #headers)
			)
		end
	end

	local encoded, output = pcall(encode_pretty, rows, headers)
	if not encoded then
		return fail("cannot encode JSON: " .. tostring(output))
	end

	vim.cmd("vnew")
	local buffer = vim.api.nvim_get_current_buf()
	vim.bo[buffer].buftype = "nofile"
	vim.bo[buffer].bufhidden = "wipe"
	vim.bo[buffer].swapfile = false
	vim.bo[buffer].filetype = "json"
	vim.api.nvim_buf_set_lines(buffer, 0, -1, false, vim.split(output, "\n"))
	vim.bo[buffer].modified = false
end

vim.api.nvim_create_user_command("CsvToJson", M.csv_to_json, {
	desc = "Convert CSV (visual selection, else whole buffer) to pretty-printed JSON in a new buffer",
	range = true,
})

return M
