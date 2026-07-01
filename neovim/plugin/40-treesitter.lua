vim.pack.add({
    { src = "https://github.com/romus204/tree-sitter-manager.nvim" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = 'main' },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter-context" },
})

require("tree-sitter-manager").setup({
    ensure_installed = {
        "c", "lua", "vim", "vimdoc", "query", "javascript", "typescript",
        "awk", "bash", "comment", "diff", "go", "hcl", "json", "proto",
        "dockerfile", "yaml", "python", "ocaml", "markdown",
    },
    auto_install = true, -- install a parser the first time a filetype is opened (replaces the old FileType install loop)
    highlight = true,    -- auto vim.treesitter.start() on FileType (replaces the old manual pcall(vim.treesitter.start))
})

-- Old nvim-treesitter `ignore` list — no longer wired up (tree-sitter-manager no-ops on
-- filetypes without a parser def). Kept for reference / as ready-made candidates for
-- `nohighlight` or `noauto_install` above if a filetype ever misbehaves:
-- "oil", "oil_preview", "mason_backdrop", "mason", "TelescopePrompt",
-- "TelescopeResults", "blink-cmp-menu", "blink-cmp-documentation",
-- "lazy_backdrop", "lazy", "qf", "man", "checkhealth", "sh"



require("nvim-treesitter-textobjects").setup({
    select = {
        lookahead = true,
    },
    move = {
        set_jumps = true,
    },
})

-- Selection keymaps
vim.keymap.set({ "x", "o" }, "af", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@function.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "if", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@function.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ac", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@class.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ic", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@class.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "aa", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@parameter.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ia", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@parameter.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ai", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@conditional.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ii", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@conditional.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "al", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@loop.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "il", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@loop.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ab", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@block.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "ib", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@block.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "as", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@statement.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "is", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@statement.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "aC", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@comment.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "iC", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@comment.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "a=", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@assignment.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "i=", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@assignment.inner", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "at", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@attribute.outer", "textobjects")
end)
vim.keymap.set({ "x", "o" }, "it", function()
    require("nvim-treesitter-textobjects.select").select_textobject("@attribute.inner", "textobjects")
end)

-- Movement keymaps - goto next start
vim.keymap.set({ "n", "x", "o" }, "]f", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@function.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]c", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@class.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]b", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@block.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]a", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@parameter.inner", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]i", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@conditional.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]l", function()
    require("nvim-treesitter-textobjects.move").goto_next_start("@loop.outer", "textobjects")
end)

-- Movement keymaps - goto next end
vim.keymap.set({ "n", "x", "o" }, "]F", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@function.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]C", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@class.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]B", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@block.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]A", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@parameter.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]I", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@conditional.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "]L", function()
    require("nvim-treesitter-textobjects.move").goto_next_end("@loop.outer", "textobjects")
end)

-- Movement keymaps - goto previous start
vim.keymap.set({ "n", "x", "o" }, "[f", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@function.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[c", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@class.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[b", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@block.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[a", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@parameter.inner", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[i", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@conditional.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[l", function()
    require("nvim-treesitter-textobjects.move").goto_previous_start("@loop.outer", "textobjects")
end)

-- Movement keymaps - goto previous end
vim.keymap.set({ "n", "x", "o" }, "[F", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@function.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[C", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@class.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[B", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@block.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[A", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@parameter.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[I", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@conditional.outer", "textobjects")
end)
vim.keymap.set({ "n", "x", "o" }, "[L", function()
    require("nvim-treesitter-textobjects.move").goto_previous_end("@loop.outer", "textobjects")
end)

-- Swap keymaps
vim.keymap.set("n", "<leader>a", function()
    require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner")
end)
vim.keymap.set("n", "<leader>A", function()
    require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner")
end)


local ts_repeat_move = require "nvim-treesitter-textobjects.repeatable_move"

-- NOTE: this might be bugged: https://github.com/nvim-treesitter/nvim-treesitter-textobjects/issues/775
-- -- vim way: ; goes to the direction you were moving.
vim.keymap.set({ "n", "x", "o" }, "<leader>;", ts_repeat_move.repeat_last_move, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "<leader>,", ts_repeat_move.repeat_last_move_opposite, { expr = true })

-- -- Optionally, make builtin f, F, t, T also repeatable with ; and ,
vim.keymap.set({ "n", "x", "o" }, "f", ts_repeat_move.builtin_f_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "F", ts_repeat_move.builtin_F_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "t", ts_repeat_move.builtin_t_expr, { expr = true })
vim.keymap.set({ "n", "x", "o" }, "T", ts_repeat_move.builtin_T_expr, { expr = true })


require('treesitter-context').setup()

vim.keymap.set("n", "[[c", function()
    require("treesitter-context").go_to_context(vim.v.count1)
end, { silent = true })
