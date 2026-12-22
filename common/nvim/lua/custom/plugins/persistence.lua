vim.pack.add({
	"https://github.com/folke/persistence.nvim",
})

require 'persistence'.setup {}

vim.keymap.set('n', '<leader>wr', function()
    require('persistence').load()
end, { desc = '[W]orkspace [R]estore' })
