# prompt.nvim

Filetype support for `*.prompt` files: markdown with foldable, highlighted XML-ish tag blocks like `<system-reminder>`.

Nested `~~~markdown` fences render as markdown instead of plain code colour.

## Requirements

Neovim with [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) and its `markdown`, `markdown_inline` and `html` parsers:

```vim
:TSInstall markdown markdown_inline html
```

## Install

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "fdarian/prompt.nvim",
  lazy = false,
  dependencies = { "nvim-treesitter/nvim-treesitter" },
}
```

`lazy = false` is required: filetype detection lives in the plugin's `plugin/` directory, so lazy-loading on `ft` can never trigger.

## nvim-ufo

Optional. To fold tag blocks with [nvim-ufo](https://github.com/kevinhwang91/nvim-ufo), pick the provider for the `prompt` filetype:

```lua
require("ufo").setup({
  provider_selector = function(bufnr, filetype, buftype)
    if filetype == "prompt" then
      return { require("prompt.folds").ufo_provider, "indent" }
    end
    return { "treesitter", "indent" }
  end,
})
```
