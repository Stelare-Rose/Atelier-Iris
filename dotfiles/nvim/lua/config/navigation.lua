local builtin = require("telescope.builtin")
vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Buffers" })
vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })

vim.keymap.set("n", "<leader>y", function() require("yazi").yazi() end, { desc = "Yazi" })

local harpoon = require("harpoon")
harpoon:setup()

vim.keymap.set("n", "<leader>a", function() harpoon:list():add() end)
vim.keymap.set("n", "<C-e>", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
vim.keymap.set("n", "<C-S-P>", function() harpoon:list():prev() end)
vim.keymap.set("n", "<C-S-N>", function() harpoon:list():next() end)
for i, key in ipairs({ "<C-h>", "<C-t>", "<C-n>", "<C-s>" }) do
  vim.keymap.set("n", key, function() harpoon:list():select(i) end)
end

-- Bye bye arrow keys
local function nope() vim.notify("Nope", vim.log.levels.INFO) end
vim.keymap.set({ "n", "i", "v", "x", "o" }, "<Up>", nope)
vim.keymap.set({ "n", "i", "v", "x", "o" }, "<Down>", nope)
vim.keymap.set({ "n", "i", "v", "x", "o" }, "<Left>", nope)
vim.keymap.set({ "n", "i", "v", "x", "o" }, "<Right>", nope)
