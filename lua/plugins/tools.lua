local search = { hidden = true, exclude = { ".cache", ".git", ".github" } }

return {
    {
        "folke/snacks.nvim",
        lazy = false,
        priority = 1000,
        opts = {
            -- Large or minified files get the filetype "bigfile", so treesitter, ftplugins and most LSP servers do not start
            bigfile = { size = 3 * 1024 * 1024 },
            indent = { scope = { enabled = false } },
            notifier = { timeout = 1000, width = { max = 50 } },
            picker = {
                layout = { preset = "vertical" },
                layouts = { vertical = { layout = { width = 0.9, height = 0.9 } } },
                sources = { files = search, grep = search, grep_word = search },
                -- Show the path in the preview title, not only the file name
                preview = function(ctx)
                    local path = Snacks.picker.util.path(ctx.item)
                    ctx.item.preview_title = ctx.item.title or path and vim.fn.fnamemodify(path, ":~:.")
                    return Snacks.picker.preview.file(ctx)
                end,
            },
            styles = { notification = { wo = { wrap = true } } },
        },
    },
    -- REST request tool
    -- (optional) go install github.com/fullstorydev/grpcurl/cmd/grpcurl@latest
    {
        "mistweaverco/kulala.nvim",
        version = "5.*",
        ft = { "http", "rest" },
        opts = {
            global_keymaps = false, -- Set keymap in autocmds,lua
        },
    },
    -- csv
    {
        "hat0uma/csvview.nvim",
        opts = {
            parser = { comments = { "#", "//" } },
            keymaps = {
                -- Text objects for selecting fields
                textobject_field_inner = { "if", mode = { "o", "x" } },
                textobject_field_outer = { "af", mode = { "o", "x" } },
                -- Excel-like navigation:
                -- Use <Tab> and <S-Tab> to move horizontally between fields.
                -- Use <Enter> and <S-Enter> to move vertically between rows and place the cursor at the end of the field.
                -- Note: In terminals, you may need to enable CSI-u mode to use <S-Tab> and <S-Enter>.
                jump_next_field_end = { "<Tab>", mode = { "n", "v" } },
                jump_prev_field_end = { "<S-Tab>", mode = { "n", "v" } },
                jump_next_row = { "<Enter>", mode = { "n", "v" } },
                jump_prev_row = { "<S-Enter>", mode = { "n", "v" } },
            },
        },
        cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle" },
    },
}
