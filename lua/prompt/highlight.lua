local tags = require("prompt.tags")

local M = {}

local namespace = vim.api.nvim_create_namespace("prompt_tags")
local registered = false

-- Above treesitter (100) and the fence captures (90/95); needed because a tag line
-- glued to a paragraph is inline text, so the html injection can't colour it.
local PRIORITY = 110

---@type table<integer, boolean>
local tag_rows = {}

local function on_win(_, _, bufnr)
	if vim.bo[bufnr].filetype ~= "prompt" then
		return false
	end
	tag_rows = {}
	for _, range in ipairs(tags.ranges(bufnr)) do
		tag_rows[range.startLine] = true
		tag_rows[range.endLine] = true
	end
end

local function on_line(_, _, bufnr, row)
	if not tag_rows[row] then
		return
	end
	local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1]
	local open, name, close = line:match("^(</?)([%w_%-]+)(>)")
	if not open then
		return
	end
	local name_end = #open + #name
	local function mark(start_col, end_col, group)
		vim.api.nvim_buf_set_extmark(bufnr, namespace, row, start_col, {
			end_col = end_col,
			hl_group = group,
			priority = PRIORITY,
			ephemeral = true,
		})
	end
	mark(0, #open, "@tag.delimiter")
	mark(#open, name_end, "@tag")
	mark(name_end, name_end + #close, "@tag.delimiter")
end

function M.setup()
	if registered then
		return
	end
	registered = true
	vim.api.nvim_set_decoration_provider(namespace, { on_win = on_win, on_line = on_line })
end

return M
