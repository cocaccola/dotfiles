vim.pack.add({
    { src = "https://github.com/lukas-reineke/indent-blankline.nvim", name = "ibl" }
})

require("ibl").setup {
    indent = {
        char = "▎",
    },
    scope = {
        show_end = false,
    },
}
