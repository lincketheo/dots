-- Telescope keymaps
vim.keymap.set('n', '<leader>ff', '<cmd>Telescope find_files<cr>')
vim.keymap.set('n', '<leader>fg', '<cmd>Telescope live_grep<cr>')
vim.keymap.set('n', '<leader>fb', '<cmd>Telescope buffers<cr>')
vim.keymap.set('n', '<leader>fh', '<cmd>Telescope help_tags<cr>')

-- Diagnostic navigation
vim.keymap.set('n', ']g', function() vim.diagnostic.jump({ count = 1 }) end)
vim.keymap.set('n', '[g', function() vim.diagnostic.jump({ count = -1 }) end)
