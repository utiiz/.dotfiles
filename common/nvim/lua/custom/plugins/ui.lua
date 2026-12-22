vim.pack.add({
	"https://github.com/rose-pine/neovim",
})

-- You can configure highlights by doing something like
vim.cmd.hi 'Comment gui=none'
vim.cmd.hi 'FloatBorder guibg=#FF0000'

require 'rose-pine'.setup {
  -- You can change the variant of the colorscheme here
  variant = 'main', -- or 'moon', 'dawn', 'main'
  disable_background = true, -- Disable background color
  disable_float_background = true, -- Disable background color for floating windows
  extend_background_behind_borders = true, -- Extend background color behind borders
  dim_inactive = {
    enabled = false, -- Dim inactive windows
    shade = 'dark', -- Shade color for inactive windows
    percentage = 0.15, -- Percentage of dimming
  },
  styles = {
    bold = true, -- Enable bold text
    italic = true, -- Enable italic text
    transparent = true, -- Enable transparent background
  },
}
vim.cmd("colorscheme rose-pine")
