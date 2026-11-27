local M = {}

local NESTED_FENCE_LANGUAGES = { markdown = true, md = true, prompt = true }

---@param lines string[]
---@return { startLine: integer, endLine: integer }[] zero-based, inclusive
function M.tag_ranges(lines)
	local ranges = {}
	local stack = {}
	local fence = nil
	-- fences of NESTED_FENCE_LANGUAGES are scanned through, but their closers must still be recognised
	local open_nested = {}

	for index, line in ipairs(lines) do
		local row = index - 1
		local fence_chars, info = line:match("^%s*(```+)%s*(.-)%s*$")
		if not fence_chars then
			fence_chars, info = line:match("^%s*(~~~+)%s*(.-)%s*$")
		end

		if fence_chars then
			local char = fence_chars:sub(1, 1)
			local length = #fence_chars
			local function closes(opener)
				return info == "" and char == opener.char and length >= opener.length
			end

			if fence then
				if closes(fence) then
					fence = nil
				end
			elseif #open_nested > 0 and closes(open_nested[#open_nested]) then
				table.remove(open_nested)
			else
				local language = info:match("^(%S+)")
				local opener = { char = char, length = length }
				if language and NESTED_FENCE_LANGUAGES[language] then
					table.insert(open_nested, opener)
				else
					fence = opener
				end
			end
		end

		if not fence and not fence_chars then
			local open_name = line:match("^<([%w_%-]+)>%s*$")
			if open_name then
				table.insert(stack, { name = open_name, row = row })
			else
				local close_name = line:match("^</([%w_%-]+)>%s*$")
				if close_name then
					for depth = #stack, 1, -1 do
						if stack[depth].name == close_name then
							local opener = stack[depth]
							for _ = #stack, depth, -1 do
								table.remove(stack)
							end
							if row > opener.row then
								table.insert(ranges, { startLine = opener.row, endLine = row })
							end
							break
						end
					end
				end
			end
		end
	end

	return ranges
end

local cache = {}

---@param bufnr integer
---@return { startLine: integer, endLine: integer }[]
function M.ranges(bufnr)
	local tick = vim.api.nvim_buf_get_changedtick(bufnr)
	local entry = cache[bufnr]
	if entry and entry.tick == tick then
		return entry.ranges
	end
	if not entry then
		vim.api.nvim_create_autocmd("BufWipeout", {
			buffer = bufnr,
			once = true,
			callback = function()
				cache[bufnr] = nil
			end,
		})
	end
	local ranges = M.tag_ranges(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false))
	cache[bufnr] = { tick = tick, ranges = ranges }
	return ranges
end

return M
