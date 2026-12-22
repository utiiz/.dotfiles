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

-- Does package.json (current directory) define this script?
local function has_script(name)
  local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(vim.fn.getcwd(), 'package.json'))
  if not ok then return false end
  local decoded, package = pcall(vim.json.decode, table.concat(lines, '\n'))
  return decoded and type(package.scripts) == 'table' and package.scripts[name] ~= nil
end

local function run_script(name)
  local pnpm = vim.uv.fs_stat(vim.fs.joinpath(vim.fn.getcwd(), 'pnpm-lock.yaml'))
  return (pnpm and 'pnpm' or 'npm') .. ' run ' .. name .. ' --'
end

neo.setup {
  floating = {
    border = 'rounded',
  },
  output = {
    use_syntax = true,
  },
  adapters = {
    require 'neotest-jest' {
      jestCommand = function(path)
        if path and path:match '%.e2e%-spec%.ts$' then return run_script 'test:e2e' end
        return run_script(has_script 'test:unit' and 'test:unit' or 'test')
      end,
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
