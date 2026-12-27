local megabyte = 1024 * 1024
local sql_sources = { inherit_defaults = true, "dadbod" }

return {
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        opts = {},
    },
    {
        "saghen/blink.cmp",
        version = "1.*",
        dependencies = { "rafamadriz/friendly-snippets", "mikavilpas/blink-ripgrep.nvim" },
        opts = {
            keymap = {
                preset = "none",
                ["<C-b>"] = { "scroll_documentation_up", "fallback" },
                ["<C-f>"] = { "scroll_documentation_down", "fallback" },
                ["<C-n>"] = { "select_next", "show" },
                ["<C-p>"] = { "select_prev", "show" },
                ["<Down>"] = { "select_next", "fallback" },
                ["<Up>"] = { "select_prev", "fallback" },
                ["<C-y>"] = { "accept", "fallback" },
                ["<C-e>"] = { "cancel", "fallback" },
                ["<CR>"] = { "accept", "fallback" },
                ["<Tab>"] = { "select_and_accept", "fallback" },
            },
            completion = {
                list = { max_items = 30, selection = { preselect = false } },
                documentation = { auto_show = true },
                ghost_text = { enabled = true },
            },
            sources = {
                default = { "lsp", "snippets", "path", "buffer", "ripgrep" },
                per_filetype = { sql = sql_sources, mysql = sql_sources, plsql = sql_sources },
                providers = {
                    -- Words are only used when the language server returns nothing
                    lsp = { fallbacks = { "buffer", "ripgrep" } },
                    buffer = {
                        min_keyword_length = 4,
                        opts = { max_async_buffer_size = megabyte, max_total_buffer_size = 2 * megabyte }, -- per file, all files
                    },
                    ripgrep = { module = "blink-ripgrep", name = "Rg", min_keyword_length = 4, max_items = 4 },
                    dadbod = { module = "vim_dadbod_completion.blink", name = "DB" },
                },
            },
            cmdline = { completion = { menu = { auto_show = true }, list = { selection = { preselect = false } } } },
        },
    },
}
