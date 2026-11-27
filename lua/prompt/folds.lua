local M = {}

-- ufo accepts a function returning ranges (or a promise of them); the treesitter
-- provider is synchronous and raises UfoFallbackException when it has no parser.
---@param bufnr integer
function M.ufo_provider(bufnr)
	local ranges = require("ufo.provider.treesitter").getFolds(bufnr)
	if ranges == nil then
		return nil
	end
	for _, range in ipairs(require("prompt.tags").ranges(bufnr)) do
		table.insert(ranges, require("ufo.model.foldingrange").new(range.startLine, range.endLine))
	end
	return ranges
end

return M
