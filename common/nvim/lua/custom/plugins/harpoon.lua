vim.pack.add({
	{
		src = "https://github.com/ThePrimeagen/harpoon",
		version = "harpoon2",
	},
})

local harpoon = require 'harpoon'
harpoon.setup {}

vim.keymap.set('n', '<leader>ha', function()
	harpoon:list():add()
end, { desc = '[H]arpoon [A]dd' })
vim.keymap.set('n', '<leader>hs', function()
	harpoon.ui:toggle_quick_menu(harpoon:list())
end, { desc = '[H]arpoon [S]how' })

-- vim.keymap.set('n', '<C-h>', function()
--   harpoon:list():select(1)
-- end)
-- vim.keymap.set('n', '<C-j>', function()
--   harpoon:list():select(2)
-- end)
-- vim.keymap.set('n', '<C-k>', function()
--   harpoon:list():select(3)
-- end)
-- vim.keymap.set('n', '<C-l>', function()
--   harpoon:list():select(4)
-- end)
