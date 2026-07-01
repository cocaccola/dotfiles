-- depends on nvim-tree/nvim-web-devicons, loaded earlier in 50-lualine / 50-markdown
vim.pack.add({
    { src = "https://github.com/folke/trouble.nvim", name = "trouble" },
})

require("trouble").setup({})

vim.keymap.set("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>",
    { desc = "Diagnostics (Trouble)" })
vim.keymap.set("n", "<leader>xb", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
    { desc = "Buffer Diagnostics (Trouble)" })
vim.keymap.set("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>",
    { desc = "Symbols (Trouble)" })
vim.keymap.set("n", "<leader>cl", "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
    { desc = "LSP Definitions / references / ... (Trouble)" })
vim.keymap.set("n", "<leader>xl", "<cmd>Trouble loclist toggle<cr>",
    { desc = "Location List (Trouble)" })
vim.keymap.set("n", "<leader>qf", "<cmd>Trouble qflist toggle<cr>",
    { desc = "Quickfix List (Trouble)" })

vim.keymap.set("n", "<M-n>", function()
    require("trouble").next({})
    require("trouble").jump({})
end, { desc = "Trouble next item" })

vim.keymap.set("n", "<M-p>", function()
    require("trouble").prev({})
    require("trouble").jump({})
end, { desc = "Trouble prev item" })

vim.keymap.set("n", "<leader>xc", function()
    require("trouble").close({})
end, { desc = "close Trouble" })
