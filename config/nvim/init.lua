vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.opt.termguicolors = true

require("config.lazy")

local builtin = require('telescope.builtin')
vim.keymap.set('n', '<Leader>ff', builtin.find_files, { desc = 'Telescope find files' })
vim.keymap.set('n', '<Leader>fg', builtin.live_grep, { desc = 'Telescope live grep' })
vim.keymap.set('n', '<Leader>fb', builtin.buffers, { desc = 'Telescope buffers' })
vim.keymap.set('n', '<Space>w', ':update<Cr>', { desc = 'Save buffer' })
vim.keymap.set('n', '<Space>W', ':update!<Cr>', { desc = 'Save buffer (force)' })
vim.keymap.set('n', '<Space>q', ':quit<Cr>', { desc = 'Quit Vim' })
vim.keymap.set('n', '<Space>Q', ':quit!<Cr>', { desc = 'Quit Vim (force)' })
vim.keymap.set('n', ':', ';', { desc = 'Swap : <-> ;' })
vim.keymap.set('n', ';', ':', { desc = 'Swap : <-> ;' })
