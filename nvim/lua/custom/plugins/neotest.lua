vim.pack.add({
    "https://github.com/nvim-neotest/nvim-nio",
    "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/antoinemadec/FixCursorHold.nvim",
    "https://github.com/nvim-neotest/neotest",
    "https://github.com/nvim-treesitter/nvim-treesitter",
    "https://github.com/nvim-neotest/neotest-jest",
    "https://github.com/marilari88/neotest-vitest",
})

local neo = require 'neotest'
neo.setup {
  floating = {
    border = 'rounded',
  },
  output = {
    use_syntax = true,
  },
  adapters = {
    require 'neotest-jest' {
      jestCommand = 'pnpm run test --',
      env = { CI = true },
      cwd = function(path)
        return vim.fn.getcwd()
      end,
    },
    require 'neotest-vitest' {
      vitestCommand = 'npx vitest --minWorkers 1 --maxWorkers 4',
    },
  },
}

vim.keymap.set('n', '<leader>tr', neo.run.run, { desc = '[T]est [R]un' })
-- vim.keymap.set('n', '<leader>to', neo.output_panel.open())
vim.keymap.set('n', '<leader>ts', neo.summary.open, { desc = '[T]est [S]ummary' })
