local CAP_L, CAP_R = "\u{e0b6}", "\u{e0b4}"

local function setup()
  local p = require("milktea.palette")()  
  local bar = "NONE"

  local function hl(fg, bg, gui) return { fg = fg, bg = bg, gui = gui } end

  local function cap(glyph, bg, padding)
    return {
      function() return glyph end,
      padding = padding,
      color = type(bg) == "function"
          and function() return hl(bg(), bar) end
        or hl(bg, bar),
    }
  end

  local function pill(bg, fg, items, gui)
    local out = { cap(CAP_L, bg, { left = 1, right = 0 }) }
    for i, item in ipairs(items) do
      item.padding = { left = i == 1 and 1 or 0, right = 1 }
      item.color = type(bg) == "function"
          and function() return hl(fg, bg(), gui) end
        or hl(fg, bg, gui)
      table.insert(out, item)
    end
    table.insert(out, cap(CAP_R, bg, 0))
    return out
  end

  local mode_hue = {
    n = p.strawberry, i = p.leaf, v = p.plum, V = p.plum, ["\22"] = p.plum,
    R = p.strawberry,
  }
  local function mode_bg() return mode_hue[vim.fn.mode():sub(1, 1)] or p.strawberry end

  local sec = { fg = p.cream, bg = bar }
  local theme = {}
  for _, m in ipairs({ "normal", "insert", "visual", "replace", "command", "terminal", "inactive" }) do
    theme[m] = { a = sec, b = sec, c = sec, x = sec, y = sec, z = sec }
  end

  local noice_search = require("noice").api.status.search

  require("lualine").setup({
    options = {
      theme = theme,
      icons_enabled = true,
      globalstatus = true,
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      refresh = { statusline = 300 },
    },
    sections = {
      lualine_a = pill(mode_bg, p.foam, { { "mode", fmt = string.lower } }, "bold"),
      lualine_b = pill(p.orange, p.cream, { { "hostname" }, { "lsp_status" } }),
      lualine_c = pill(p.lemon or p.orange, p.cream, {
        { noice_search.get, cond = noice_search.has },
      }),
      lualine_x = pill(p.blueberry, p.cream, {
        { "branch" },
        { "diff", colored = false, symbols = { added = "+", modified = "~", removed = "-" } },
        {
          "diagnostics",
          colored = false,
          symbols = { error = "\u{f057} ", warn = "\u{f071} ", info = "\u{f05a} ", hint = "\u{f0eb} " },
        },
      }, "bold"),
      lualine_y = pill(p.grape, p.cream, { { "location" }, { "progress" } }),
      lualine_z = pill(p.lilac, p.foam, {
        { "filename", symbols = { modified = " ●", readonly = " \u{f023}", unnamed = "[no name]" } },
      }, "bold"),
    },
  })
  for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
    vim.api.nvim_set_hl(0, group, { fg = "NONE", bg = "NONE" })
  end
end

setup()
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function() 
    vim.schedule(setup)
  end,
})
