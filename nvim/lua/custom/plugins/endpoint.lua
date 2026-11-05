vim.pack.add({
	"https://github.com/zerochae/endpoint.nvim",
	"https://github.com/nvim-telescope/telescope.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/stevearc/dressing.nvim",
})

local endpoint = require 'endpoint'
endpoint.setup {}

vim.keymap.set('n', '<leader>se', endpoint.find, { desc = '[S]earch [E]ndpoint' })
