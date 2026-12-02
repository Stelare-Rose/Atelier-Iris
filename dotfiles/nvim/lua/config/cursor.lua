
local function setup()
  vim.notify("smear setup ran")
  local p = require("milktea.palette")()
  require("smear_cursor").setup({
    cursor_color = p.pink,
    stiffness = 0.8,
    trailing_stiffness = 0.5,
    distance_stop_animating = 0.5,
    gamma = 1,
    transparent_bg_fallback_color = p.foam,
    hide_target_hack = false,
  })
end

setup()
vim.api.nvim_create_autocmd("ColorScheme", { callback = setup })
