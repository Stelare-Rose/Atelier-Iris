require("nvim-treesitter").setup()

local ts_skip = { dart = true, qml = true }
vim.api.nvim_create_autocmd("FileType", {
  callback = function(event)
    if ts_skip[event.match] then return end
    if not pcall(vim.treesitter.start) then return end
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
