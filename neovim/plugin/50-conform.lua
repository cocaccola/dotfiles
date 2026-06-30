vim.pack.add({
    { src = "https://github.com/stevearc/conform.nvim", name = "conform.nvim" }
})

require('conform').setup({
    -- Define your formatters
    formatters_by_ft = {
        javascript = { "prettierd", "prettier", stop_after_first = true },
        python = { "isort", "ruff_format" },
    },
    -- Set default options
    default_format_opts = {
        lsp_format = "fallback",
    },
    -- Set up format-on-save
    format_on_save = { timeout_ms = 500 },
})

vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
