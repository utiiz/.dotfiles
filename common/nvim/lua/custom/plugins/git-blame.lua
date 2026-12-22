vim.pack.add({
	"https://github.com/f-person/git-blame.nvim",
})

-- Self-hosted GitLab domains: see vim.g.gitblame_remote_domains in ~/.config/dotfiles/nvim.lua

vim.g.gitblame_date_format = '%d/%m/%Y'
vim.g.gitblame_display_virtual_text = 0
vim.g.gitblame_delay = 50
vim.g.gitblame_message_template = '<author> • <date>'
vim.g.gitblame_message_when_not_committed = 'Oh please, commit this !'
