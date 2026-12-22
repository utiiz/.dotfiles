vim.pack.add({
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/stevearc/dressing.nvim",
})

-- The GitHub repository (zerochae/endpoint.nvim, MIT) was removed:
-- commit 46fd180 is kept in pack/vendor/opt
vim.cmd.packadd 'endpoint.nvim'

local endpoint = require 'endpoint'
endpoint.setup {}

vim.keymap.set('n', '<leader>se', endpoint.find, { desc = '[S]earch [E]ndpoint' })
