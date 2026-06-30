vim.pack.add({
    { src = "https://github.com/nvim-lua/plenary.nvim",    name = "plenary" },
    { src = "https://github.com/folke/todo-comments.nvim", name = "todo-comments" },
})

require('todo-comments').setup({
    search = {
        command = "rg",
        args = {
            "--color=never",
            "--no-heading",
            "--with-filename",
            "--line-number",
            "--column",
            "--glob=!node_modules/*",
            "--glob=!.git",
            "--hidden",
        },
        -- regex that will be used to match keywords.
        -- don't replace the (KEYWORDS) placeholder
        pattern = [[\b(KEYWORDS):]], -- ripgrep regex
        -- pattern = [[\b(KEYWORDS)\b]], -- match without the extra colon. You'll likely get false positives
    },
})

-- Keymaps live in after/plugin/todo-comments.lua (Todo* user commands)
