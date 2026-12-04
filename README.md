# normalize-paste.nvim

A small Neovim plugin for cleaning code copied from web browsers.

It does a set of Unicode-to-ASCII fixes rather than trying transliterate all Unicode.

## Features

- Converts Unicode space characters to ordinary ASCII spaces, while preserving tabs, ordinary spaces, and line endings.
- Converts _smart quotes_ to ASCII quotes.
- Converts Unicode hyphens, en/em dashes, and the Unicode minus sign to `-`.
- Removes zero-width and other invisible formatting characters that can bork pasted code.
- Reports remaining non-ASCII character using Neovim's quickfix list.
- All commands accept ranges and work with visual selections.

## Installation

### lazy.nvim

```lua
{
  "alpayne/normalize-paste.nvim",
  opts = {},
}
```

`opts = {}` causes lazy.nvim to call `require("normalize-paste").setup({})`. The plugin commands themselves are registered automatically from `plugin/normalize-paste.lua`.

If you do not need configuration, `opts` can be omitted entirely.

## Configuration

The only current option controls whether `:CheckPaste` automatically opens the quickfix window:

```lua
{
  "alpayne/normalize-paste.nvim",
  opts = {
    open_quickfix = true,
  },
}
```

Set `open_quickfix = false` if you prefer to populate the quickfix list without opening it automatically.

## Commands

### `:NormalizePaste`

Runs all fixes over the current range:

1. Unicode whitespace to ASCII space.
2. Smart/typographic quotes to ASCII quotes.
3. Unicode dashes/hyphens to ASCII `-`.
4. Remove zero-width/invisible characters.

Whole buffer:

```vim
:NormalizePaste
```

Visual selection:

```vim
:'<,'>NormalizePaste
```

### `:CheckPaste`

Reports every remaining non-ASCII character in the selected range. Each finding is added to Neovim's quickfix list with its buffer, line, and byte column.

```vim
:CheckPaste
```

Navigate findings with normal quickfix commands:

```vim
:cnext
:cprev
:cfirst
:clast
:copen
```

Unknown Unicode is reported but is never modified. For example, `é` in a URL, comment, or string is left intact and appears as `non-ASCII character` in the quickfix list.

### Individual commands

- `:NormalizeWhitespace`
- `:NormalizeQuotes`
- `:NormalizeDashes`
- `:RemoveInvisibleCharacters`

These accept the same ranges as `:NormalizePaste`.

## Optional mappings

```lua
vim.keymap.set({ "n", "x" }, "<leader>pn", "<cmd>NormalizePaste<cr>", {
  desc = "Normalize pasted text",
})

vim.keymap.set({ "n", "x" }, "<leader>pc", "<cmd>CheckPaste<cr>", {
  desc = "Check pasted text",
})
```
