vim.pack.add({
    { src = "https://github.com/mbbill/undotree" },
})

vim.g.undotree_WindowLayout = 2
vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle, { desc = 'Toggle UndoTree' })
