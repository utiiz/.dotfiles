vim.keymap.set('x', 'p', [["_dP]])
vim.keymap.set('i', '<C-c>', '<Esc>')
vim.keymap.set('i', 'jj', '<Esc>')
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('v', '<', '<gv')
vim.keymap.set('v', '>', '>gv')

vim.keymap.set({ 'n', 'v' }, '<leader>y', [["+y]])
vim.keymap.set('n', '<leader>Y', [["+Y]])

vim.keymap.set({ 'n', 'v' }, '<leader>d', [["_d]])

-- Diagnostic keymaps
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous [D]iagnostic message' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next [D]iagnostic message' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Zoom
-- vim.keymap.set('n', '<leader>zi', '<cmd>:tabnew %<cr>', { desc = '[Z]oom [I]n' })
vim.keymap.set('n', '<leader>zi', function()
  local window = vim.api.nvim_get_current_win()
  -- Tab new current file and cursor position
  vim.cmd ':tabnew %'
  vim.api.nvim_win_set_cursor(0, vim.api.nvim_win_get_cursor(window))
end, { desc = '[Z]oom [I]n' })
vim.keymap.set('n', '<leader>zo', '<cmd>:tabclose<cr>', { desc = '[Z]oom [O]ut' })

-- Split
vim.keymap.set('n', '<leader>wsh', '<cmd>:split<cr>', { desc = '[W]orkspace [S]plit [H]orizontal' })
vim.keymap.set('n', '<leader>wsv', '<cmd>:vsplit<cr>', { desc = '[W]orkspace [S]plit [V]ertical' })

-- Clipboard the current file path
vim.keymap.set('n', '<leader>yp', '<cmd>let @+ = "npm run test:unit -- " .. expand("%")<cr>', {
  desc = '[Y]ank [P]ath as test command',
})
