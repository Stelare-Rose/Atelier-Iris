local function apply_system_appearance()
  local result = vim.fn.system({ "dconf", "read", "/org/gnome/desktop/interface/color-scheme" })
  -- Setting 'background' makes Neovim reload the active colorscheme on its own.
  vim.o.background = result:find("prefer%-dark") and "dark" or "light"
end

apply_system_appearance()

vim.api.nvim_create_autocmd("Signal", {
  pattern = "SIGUSR1",
  -- Defer so the colorscheme reload (and its ColorScheme event) is not
  -- swallowed as a nested autocommand. Lualine and smear_cursor only update
  -- on ColorScheme, so otherwise they keep the previous palette.
  callback = function()
    vim.schedule(function()
      apply_system_appearance()
      vim.cmd("redraw!")
    end)
  end,
})

vim.cmd.colorscheme("milktea")
