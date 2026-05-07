vim.api.nvim_create_autocmd('VimEnter', {
  desc = 'Set background color to NONE',
  group = vim.api.nvim_create_augroup('set-background-none', { clear = true }),
  callback = function()
    -- Set background color to NONE
    vim.cmd 'hi Normal ctermbg=NONE guibg=NONE'
    vim.cmd 'hi FidgetTitle ctermbg=NONE guibg=NONE'
    vim.cmd 'hi FidgetTask ctermbg=NONE guibg=NONE'
    vim.cmd 'hi NormalFloat ctermbg=NONE guibg=NONE'
    vim.cmd 'hi NormalNC ctermbg=NONE guibg=NONE'
    vim.cmd 'hi TelescopeNormal ctermbg=NONE guibg=NONE'
    vim.cmd 'hi TelescopeBorder ctermbg=NONE guibg=NONE'
    vim.cmd 'hi CursorLine ctermbg=NONE guibg=NONE'
    vim.cmd 'hi MiniStatuslineDevinfo ctermbg=NONE guibg=NONE'
    vim.cmd 'hi MiniStatuslineFilename ctermbg=NONE guibg=NONE'

    vim.cmd 'hi DiffAdd ctermbg=NONE guibg=NONE'
    vim.cmd 'hi DiffChange ctermbg=NONE guibg=NONE'
    vim.cmd 'hi DiffDelete ctermbg=NONE guibg=NONE'
    vim.cmd 'hi DiffText ctermbg=NONE guibg=NONE'

    vim.diagnostic.config {
      float = {
        border = 'rounded', -- Set the border style for diagnostic floating windows
      },
    }
  end,
})

vim.api.nvim_create_autocmd('ColorScheme', {
  callback = function()
    vim.api.nvim_set_hl(0, 'NestService', { fg = '#31748f' })
    vim.api.nvim_set_hl(0, 'NestModule', { fg = '#f6c177' })
    vim.api.nvim_set_hl(0, 'NestController', { fg = '#eb6f92' })
  end,
})
