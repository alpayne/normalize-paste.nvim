if vim.g.loaded_normalize_paste_nvim == 1 then
  return
end
vim.g.loaded_normalize_paste_nvim = 1

local normalize = require("normalize-paste")

local commands = {
  NormalizeWhitespace = { normalize.normalize_whitespace, "Normalize Unicode spaces introduced by copied text" },
  NormalizeQuotes = { normalize.normalize_quotes, "Normalize Unicode quotes to ASCII quotes" },
  NormalizeDashes = { normalize.normalize_dashes, "Normalize Unicode dashes to ASCII hyphens" },
  RemoveInvisibleCharacters = { normalize.remove_invisible_characters, "Remove suspicious invisible Unicode characters" },
  NormalizePaste = { normalize.normalize, "Normalize code copied from rendered sources" },
  CheckPaste = { normalize.check, "Report suspicious non-ASCII characters in quickfix" },
}

for name, command in pairs(commands) do
  vim.api.nvim_create_user_command(name, command[1], { range = "%", desc = command[2] })
end
