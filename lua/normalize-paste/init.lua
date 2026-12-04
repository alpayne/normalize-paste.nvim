local M = {}

local defaults = {
  open_quickfix = true,
}

local config = vim.deepcopy(defaults)

-- Unicode space characters commonly introduced when copying text
-- from browsers, documentation, Word, Teams, etc.
--
-- Intentionally excluded:
--   U+0009  TAB
--   U+000A  LF
--   U+000D  CR
--   U+0020  ordinary ASCII space
--   U+2028  LINE SEPARATOR
--   U+2029  PARAGRAPH SEPARATOR
local whitespace_pattern = table.concat({
  "\\%u0085", -- NEXT LINE
  "\\%u00A0", -- NO-BREAK SPACE
  "\\%u1680", -- OGHAM SPACE MARK
  "\\%u2000", -- EN QUAD
  "\\%u2001", -- EM QUAD
  "\\%u2002", -- EN SPACE
  "\\%u2003", -- EM SPACE
  "\\%u2004", -- THREE-PER-EM SPACE
  "\\%u2005", -- FOUR-PER-EM SPACE
  "\\%u2006", -- SIX-PER-EM SPACE
  "\\%u2007", -- FIGURE SPACE
  "\\%u2008", -- PUNCTUATION SPACE
  "\\%u2009", -- THIN SPACE
  "\\%u200A", -- HAIR SPACE
  "\\%u202F", -- NARROW NO-BREAK SPACE
  "\\%u205F", -- MEDIUM MATHEMATICAL SPACE
  "\\%u3000", -- IDEOGRAPHIC SPACE
}, "\\|")

local quote_replacements = {
  ["‘"] = "'", -- U+2018 LEFT SINGLE QUOTATION MARK
  ["’"] = "'", -- U+2019 RIGHT SINGLE QUOTATION MARK
  ["‚"] = "'", -- U+201A SINGLE LOW-9 QUOTATION MARK
  ["‛"] = "'", -- U+201B SINGLE HIGH-REVERSED-9 QUOTATION MARK

  ["“"] = '"', -- U+201C LEFT DOUBLE QUOTATION MARK
  ["”"] = '"', -- U+201D RIGHT DOUBLE QUOTATION MARK
  ["„"] = '"', -- U+201E DOUBLE LOW-9 QUOTATION MARK
  ["‟"] = '"', -- U+201F DOUBLE HIGH-REVERSED-9 QUOTATION MARK
}

local dash_replacements = {
  ["‐"] = "-", -- U+2010 HYPHEN
  ["‑"] = "-", -- U+2011 NON-BREAKING HYPHEN
  ["–"] = "-", -- U+2013 EN DASH
  ["—"] = "-", -- U+2014 EM DASH
  ["−"] = "-", -- U+2212 MINUS SIGN
}

local invisible_characters = {
  ["​"] = true, -- U+200B ZERO WIDTH SPACE
  ["‌"] = true, -- U+200C ZERO WIDTH NON-JOINER
  ["‍"] = true, -- U+200D ZERO WIDTH JOINER
  ["⁠"] = true, -- U+2060 WORD JOINER
  ["﻿"] = true, -- U+FEFF ZERO WIDTH NO-BREAK SPACE / BOM
}

-- Human-readable names for characters that NormalizePaste recognizes.
-- CheckPaste reports other non-ASCII characters as "non-ASCII character"
-- without modifying them.
local known_characters = {
  [0x0085] = "NEXT LINE",
  [0x00A0] = "NO-BREAK SPACE",
  [0x1680] = "OGHAM SPACE MARK",

  [0x2000] = "EN QUAD",
  [0x2001] = "EM QUAD",
  [0x2002] = "EN SPACE",
  [0x2003] = "EM SPACE",
  [0x2004] = "THREE-PER-EM SPACE",
  [0x2005] = "FOUR-PER-EM SPACE",
  [0x2006] = "SIX-PER-EM SPACE",
  [0x2007] = "FIGURE SPACE",
  [0x2008] = "PUNCTUATION SPACE",
  [0x2009] = "THIN SPACE",
  [0x200A] = "HAIR SPACE",

  [0x200B] = "ZERO WIDTH SPACE",
  [0x200C] = "ZERO WIDTH NON-JOINER",
  [0x200D] = "ZERO WIDTH JOINER",

  [0x2010] = "HYPHEN",
  [0x2011] = "NON-BREAKING HYPHEN",
  [0x2013] = "EN DASH",
  [0x2014] = "EM DASH",

  [0x2018] = "LEFT SINGLE QUOTATION MARK",
  [0x2019] = "RIGHT SINGLE QUOTATION MARK",
  [0x201A] = "SINGLE LOW-9 QUOTATION MARK",
  [0x201B] = "SINGLE HIGH-REVERSED-9 QUOTATION MARK",

  [0x201C] = "LEFT DOUBLE QUOTATION MARK",
  [0x201D] = "RIGHT DOUBLE QUOTATION MARK",
  [0x201E] = "DOUBLE LOW-9 QUOTATION MARK",
  [0x201F] = "DOUBLE HIGH-REVERSED-9 QUOTATION MARK",

  [0x202F] = "NARROW NO-BREAK SPACE",
  [0x205F] = "MEDIUM MATHEMATICAL SPACE",
  [0x2060] = "WORD JOINER",
  [0x2212] = "MINUS SIGN",
  [0x3000] = "IDEOGRAPHIC SPACE",
  [0xFEFF] = "ZERO WIDTH NO-BREAK SPACE / BOM",
}

local function get_range(opts)
  return opts.line1 or 1,
    opts.line2 or vim.api.nvim_buf_line_count(0)
end

local function transform_lines(opts, transform)
  local start_line, end_line = get_range(opts)

  local lines = vim.api.nvim_buf_get_lines(
    0,
    start_line - 1,
    end_line,
    false
  )

  for index, line in ipairs(lines) do
    lines[index] = transform(line)
  end

  vim.api.nvim_buf_set_lines(
    0,
    start_line - 1,
    end_line,
    false,
    lines
  )
end

function M.normalize_whitespace(opts)
  local start_line, end_line = get_range(opts)

  vim.cmd(
    string.format(
      "%d,%ds/\\(%s\\)/ /ge",
      start_line,
      end_line,
      whitespace_pattern
    )
  )
end

function M.normalize_quotes(opts)
  transform_lines(opts, function(line)
    for unicode_quote, ascii_quote in pairs(quote_replacements) do
      line = line:gsub(unicode_quote, ascii_quote)
    end

    return line
  end)
end

function M.normalize_dashes(opts)
  transform_lines(opts, function(line)
    for unicode_dash, ascii_dash in pairs(dash_replacements) do
      line = line:gsub(unicode_dash, ascii_dash)
    end

    return line
  end)
end

function M.remove_invisible_characters(opts)
  transform_lines(opts, function(line)
    for character in pairs(invisible_characters) do
      line = line:gsub(character, "")
    end

    return line
  end)
end

function M.normalize(opts)
  M.normalize_whitespace(opts)
  M.normalize_quotes(opts)
  M.normalize_dashes(opts)
  M.remove_invisible_characters(opts)
end

function M.check(opts)
  local start_line, end_line = get_range(opts)

  local lines = vim.api.nvim_buf_get_lines(
    0,
    start_line - 1,
    end_line,
    false
  )

  local bufnr = vim.api.nvim_get_current_buf()
  local findings = {}

  for line_offset, line in ipairs(lines) do
    local line_number = start_line + line_offset - 1
    local char_count = vim.fn.strchars(line)

    for char_index = 0, char_count - 1 do
      local character = vim.fn.strcharpart(
        line,
        char_index,
        1
      )

      local codepoint = vim.fn.char2nr(character)

      if codepoint > 0x7F then
        -- Quickfix columns use 1-based byte positions, not character
        -- or screen columns. Calculate the byte position of the
        -- character by measuring the UTF-8 prefix preceding it.
        local prefix = vim.fn.strcharpart(
          line,
          0,
          char_index
        )

        local byte_position = #prefix + 1

        local name =
          known_characters[codepoint]
          or "non-ASCII character"

        findings[#findings + 1] = {
          bufnr = bufnr,
          lnum = line_number,
          col = byte_position,
          text = string.format(
            "U+%04X %s [%s]",
            codepoint,
            name,
            character
          ),
        }
      end
    end
  end

  vim.fn.setqflist(
    {},
    "r",
    {
      title = "CheckPaste: suspicious characters",
      items = findings,
    }
  )

  if #findings == 0 then
    vim.notify(
      "CheckPaste: no suspicious characters found",
      vim.log.levels.INFO
    )

    return
  end

  vim.notify(
    string.format(
      "CheckPaste: found %d suspicious character%s",
      #findings,
      #findings == 1 and "" or "s"
    ),
    vim.log.levels.WARN
  )

  if config.open_quickfix then
    vim.cmd("copen")
  end
end

function M.setup(opts)
  config = vim.tbl_deep_extend(
    "force",
    vim.deepcopy(defaults),
    opts or {}
  )
end

return M
