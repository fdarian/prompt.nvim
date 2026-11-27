vim.filetype.add({ extension = { prompt = "prompt" } })

local function define_fence_highlight()
	vim.api.nvim_set_hl(0, "@prompt.fence", { link = "Normal", default = true })
end

define_fence_highlight()
vim.api.nvim_create_autocmd("ColorScheme", { callback = define_fence_highlight })
