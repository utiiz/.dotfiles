vim.pack.add({
	"https://github.com/nvim-tree/nvim-web-devicons",
	"https://github.com/stevearc/oil.nvim",
})

require 'oil'.setup {
    columns = {
      {
        'icon',
      },
    },
    keymaps = {
      ['<C-h>'] = false,
      ['<M-h>'] = 'actions.select_split',
    },
    view_options = {
      show_hidden = true,
    },
}

local devicons = require 'nvim-web-devicons'

devicons.setup {}

local orig_get_icon = devicons.get_icon

devicons.get_icon = function(name, ext, opts)
if name:match '%.service%.ts$' then
  return '', 'NestService'
elseif name:match '%.module%.ts$' then
  return '', 'NestModule'
elseif name:match '%.controller%.ts$' then
  return '', 'NestController'
elseif name:match '%.service%.spec%.ts$' then
  return '', 'NestService'
elseif name:match '%.module%.spec%.ts$' then
  return '', 'NestModule'
elseif name:match '%.controller%.spec%.ts$' then
  return '', 'NestController'
end

return orig_get_icon(name, ext, opts)
end

vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })
vim.keymap.set('n', '<leader>-', require('oil').toggle_float)
