-- Registering the markdown parser under its own language name makes Neovim load
-- queries/prompt/ instead of markdown's, so markdown buffers are unaffected.
local parser_path = vim.api.nvim_get_runtime_file("parser/markdown.so", false)[1]
if not parser_path then
	error("prompt ftplugin: parser/markdown.so not found on the runtimepath")
end
vim.treesitter.language.add("prompt", { path = parser_path, symbol_name = "markdown" })

vim.cmd("runtime! ftplugin/markdown.vim ftplugin/markdown.lua after/ftplugin/markdown.lua")

-- Mirrors the markdown FileType autocmd in lua/fdarian/init.lua
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.breakindent = true
vim.opt_local.textwidth = 0
vim.opt_local.conceallevel = 2

vim.treesitter.start(vim.api.nvim_get_current_buf(), "prompt")

require("prompt.highlight").setup()
