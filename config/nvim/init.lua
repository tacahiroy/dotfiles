vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.opt.termguicolors = true

require("config.lazy")

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<Leader>ff', function() builtin.find_files({hidden=true, no_ignore=false}) end, { desc = 'Telescope find files' })
vim.keymap.set('n', '<Leader>fF', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<Leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<Leader>fb', builtin.buffers, { desc = 'Telescope buffers' })

vim.keymap.set('n', '<Leader>w', ':update<Cr>', { desc = 'Save buffer' })
vim.keymap.set('n', '<Leader>W', ':update!<Cr>', { desc = 'Save buffer (force)' })
vim.keymap.set('n', '<Leader>q', ':quit<Cr>', { desc = 'Quit Vim' })
vim.keymap.set('n', '<Leader>Q', ':quit!<Cr>', { desc = 'Quit Vim (force)' })
vim.keymap.set('n', '<Space>', ':', { desc = 'Swap : <-> ;' })

vim.keymap.set('n', 'q', '<Nop>', { desc = 'Disable' })
vim.keymap.set('n', 'Q', 'q', { desc = 'Record macro' })
vim.keymap.set('n', 'Y', 'y$', { desc = 'Yank to the end of line' })
vim.keymap.set('n', '<C-l>', ':nohlsearch<Cr>', { desc = 'Clear highlight' })

vim.keymap.set("n", "<Leader>fm", function()
  require("telescope").extensions.frecency.frecency {}
end)

-- You can use with telescope's options
vim.keymap.set("n", "<Leader>fs", function()
  require("telescope").extensions.frecency.frecency {
    workspace = "CWD",
    path_display = { "shorten" },
    theme = "ivy",
  }
end)

-- vim-commentary
vim.keymap.set('n', '<Leader>cc', '<Plug>CommentaryLine')
vim.keymap.set('n', '<Leader>yc', 'yygccp', { remap=true })
vim.keymap.set('x', '<Leader>cc', 'gc', { remap=true })
vim.keymap.set('x', '<Leader>yc', 'ygvgcgv<Esc>p', { remap=true })

-- vim-surround
vim.keymap.set('n', 'ye', 'ys$')
vim.keymap.set('x', 's', '<Plug>VSurrond')

vim.o.background = 'dark'
vim.cmd.colorscheme "catppuccin-nvim"

vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2

