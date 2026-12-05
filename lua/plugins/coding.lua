return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "master",
        build = ":TSUpdate",
        dependencies = {
            -- Pin to master: the default branch (main) needs nvim-treesitter main (Neovim 0.12+)
            -- and ignores the `textobjects` options below, so af/if would not be mapped.
            { "nvim-treesitter/nvim-treesitter-textobjects", branch = "master" },
            {
                "nvim-treesitter/nvim-treesitter-context",
                config = function()
                    local function is_large_file(buf)
                        local max_filesize = 3 * 1024 * 1024
                        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
                        return ok and stats and stats.size > max_filesize
                    end

                    require("treesitter-context").setup({
                        enable = true,
                        max_lines = 2,
                        min_window_height = 0,
                        multiline_threshold = 20,
                        trim_scope = "outer",
                        mode = "cursor",
                    })

                    vim.api.nvim_create_autocmd("BufEnter", {
                        callback = function(args)
                            if is_large_file(args.buf) then
                                pcall(vim.cmd, "TSContextDisable")
                            else
                                pcall(vim.cmd, "TSContextEnable")
                            end
                        end,
                    })
                end,
            },
        },
        config = function()
            local configs = require("nvim-treesitter.configs")

            local max_filesize = 3 * 1024 * 1024 -- 3 MB

            local function is_large_file(buf)
                local name = vim.api.nvim_buf_get_name(buf)
                if name == "" then
                    return false
                end

                local ok, stat = pcall(vim.uv.fs_stat, name)
                return ok and stat and stat.size > max_filesize
            end

            -- With treesitter highlighting on, matchparen costs ~10 ms per 1000 chars of line
            -- on every bracket, so minified one-line bundles take seconds per cursor move.
            local max_line_length = 3000

            local function has_long_line(buf)
                for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
                    if #line > max_line_length then
                        return true
                    end
                end
                return false
            end

            configs.setup({
                ensure_installed = {
                    "c",
                    "lua",
                    "vim",
                    "vimdoc",
                    "go",
                    "cmake",
                    "python",
                    "rust",
                    "javascript",
                    "typescript",
                    "html",
                    "arduino",
                    "markdown",
                    "markdown_inline",
                    "json",
                    "xml",
                    "comment",
                },
                auto_install = true,
                sync_install = false,
                highlight = {
                    enable = true,
                    disable = function(lang, buf)
                        -- default csv syntax highlight is better
                        return lang == "csv" or is_large_file(buf) or has_long_line(buf)
                    end,
                },
                indent = { enable = false }, -- Doesn't work for tsx
                textobjects = {
                    select = {
                        enable = true,
                        disable = function(_, buf)
                            return is_large_file(buf)
                        end,
                        -- Automatically jump forward to textobj, similar to targets.vim
                        lookahead = true,
                        keymaps = {
                            ["af"] = { query = "@function.outer", desc = "Select outer part of a function" },
                            ["if"] = { query = "@function.inner", desc = "Select inner part of a function" },
                            ["ac"] = { query = "@class.outer", desc = "Select outer part of a class" },
                            ["ic"] = { query = "@class.inner", desc = "Select inner part of a class region" },
                        },
                    },
                    swap = {
                        enable = false,
                    },
                    move = {
                        enable = false,
                    },
                },
            })
        end,
    },
    {
        "williamboman/mason.nvim",
        version = "^2.0.0",
        config = function()
            local configs = require("mason")
            configs.setup({
                ui = {
                    icons = {
                        package_installed = "✓",
                        package_pending = "➜",
                        package_uninstalled = "✗",
                    },
                },
            })
        end,
    },
    {
        "mason-org/mason-lspconfig.nvim",
        version = "^2.0.0",
        opts = {},
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
            "neovim/nvim-lspconfig",
        },
        config = function()
            require("mason-lspconfig").setup({
                automatic_enable = false,
                ensure_installed = {
                    "typos_lsp",
                },
            })
        end,
    },
    {
        "windwp/nvim-ts-autotag",
        event = { "BufNewFile", "BufReadPre" },
        config = function()
            require("nvim-ts-autotag").setup({
                opts = {
                    -- Defaults
                    enable_close = true, -- Auto close tags
                    enable_rename = true, -- Auto rename pairs of tags
                    enable_close_on_slash = false, -- Auto close on trailing </
                },
            })
        end,
    },
    {
        "neovim/nvim-lspconfig",
        config = function()
            local capabilities = vim.lsp.protocol.make_client_capabilities()
            -- PlatformIO setting
            vim.lsp.config("clangd", {
                capabilities = capabilities,
                cmd = {
                    "clangd",
                    "--background-index",
                    "--query-driver="
                        .. os.getenv("HOME")
                        .. "/.platformio/packages/toolchain-riscv32-esp/bin/riscv32-esp-elf-g*",
                },
                filetypes = { "c", "cpp" },
            })
            vim.lsp.config("ruff", {
                capabilities = capabilities,
                on_attach = function(client, bufnr)
                    -- Disable hover in favor of Pyright
                    client.server_capabilities.hoverProvider = false
                end,
            })
            vim.lsp.config("basedpyright", {
                capabilities = capabilities,
                settings = {
                    basedpyright = {
                        analysis = {
                            -- Ignore all files for analysis to exclusively use Ruff for linting
                            ignore = { "*" },
                            --
                            typeCheckingMode = "off", -- "off", "basic", "standard", "strict", "recommended", "all"
                            autoImportCompletions = false,
                            diagnosticSeverityOverrides = {
                                reportTypeCommentUsage = "none",
                                -- Use ruff instead of the following
                                reportUnusedImport = "none",
                                reportUnusedVariable = "none",
                            },
                            inlayHints = {
                                variableTypes = true,
                                functionReturnTypes = true,
                                pytestParameters = true,
                                callArgumentNames = true,
                            },
                        },
                    },
                },
            })
            vim.lsp.config("biome", { capabilities = capabilities })
            vim.lsp.config("typos_lsp", {})
            vim.lsp.config("gopls", { capabilities = capabilities })
            vim.lsp.config("zls", { capabilities = capabilities })
            -- lspconfig.rust_analyzer.setup({ capabilities = capabilities }) -- rustaceanvim handle this part
            -- lspconfig.jsonls.setup({ capabilities = capabilities })
            vim.lsp.config("graphql", { capabilities = capabilities })
            vim.lsp.config("julials", {
                capabilities = capabilities,
                cmd = {
                    "julia",
                    "--startup-file=no",
                    "--history-file=no",
                    "-e",
                    [[
                        pushfirst!(LOAD_PATH, joinpath(first(DEPOT_PATH), "environments", "nvim-lspconfig"))
                        using LanguageServer
                        popfirst!(LOAD_PATH)
                        LanguageServer.runserver()
                    ]],
                },
            })
            vim.lsp.enable({ "typos_lsp", "ruff", "basedpyright", "biome", "jdtls", "clangd" })
            local hostname = vim.uv.os_gethostname()
            if hostname == "ren-thinkpad" or hostname == "rkmb.local" then
                vim.lsp.enable({ "gopls", "julials" })
            end
            vim.lsp.inlay_hint.enable(true)
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("LspFoldingOverride", { clear = true }),
                callback = function(args)
                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    if client and client.supports_method("textDocument/foldingRange") then
                        vim.wo.foldmethod = "expr"
                        vim.wo.foldexpr = "v:lua.vim.lsp.foldexpr()"
                    end
                end,
            })
            local base_severity = vim.diagnostic.severity.HINT
            vim.diagnostic.config({
                -- Check keymap for cycling diagnostic severity levels
                underline = {
                    severity = { min = base_severity },
                },
                virtual_text = {
                    source = "always",
                    severity = { min = base_severity },
                },
                signs = { priority = 10 },
                float = {
                    border = "rounded",
                    source = "always",
                },
                update_in_insert = false,
                severity_sort = true,
            })
        end,
    },
    {
        "mrcjkb/rustaceanvim",
        version = "^8", -- v9+ requires Neovim 0.12
        lazy = false, -- This plugin is already lazy
        init = function()
            vim.g.rustaceanvim = {
                server = {
                    default_settings = {
                        ["rust-analyzer"] = {
                            completion = { autoimport = { enable = false } },
                            -- Checks build into target/rust-analyzer, so they don't hold the lock cargo test needs.
                            cargo = { targetDir = true },
                        },
                    },
                    -- Neovim 0.11 doesn't implement workspace/diagnostic/refresh, so pull diagnostics
                    -- ("inactive code") stay stale once rust-analyzer finishes (re)loading a project.
                    -- Neovim 0.12 handles it natively: delete `capabilities` and `handlers` after upgrading.
                    -- rustaceanvim v6+ no longer adds nvim-cmp's completion capabilities by itself.
                    capabilities = vim.tbl_deep_extend("force", require("cmp_nvim_lsp").default_capabilities(), {
                        workspace = { diagnostics = { refreshSupport = true } },
                    }),
                    handlers = {
                        ["workspace/diagnostic/refresh"] = function(_, _, ctx)
                            local client = assert(vim.lsp.get_client_by_id(ctx.client_id))
                            for _, bufnr in ipairs(vim.lsp.get_buffers_by_client_id(ctx.client_id)) do
                                local params = { textDocument = vim.lsp.util.make_text_document_params(bufnr) }
                                client:request("textDocument/diagnostic", params, nil, bufnr)
                            end
                            return vim.NIL
                        end,
                    },
                },
            }
            vim.api.nvim_create_user_command("RustFeatures", function(opts)
                assert(vim.bo.filetype == "rust", ":RustFeatures needs a Rust buffer")
                -- Assigned, not vim.lsp.config(name, cfg): that form deep-merges, so an empty list
                -- wouldn't clear the previous one. rustaceanvim merges this in on every start.
                vim.lsp.config["rust-analyzer"] = {
                    default_settings = { ["rust-analyzer"] = { cargo = { features = opts.fargs } } },
                }
                vim.cmd.RustAnalyzer("restart")
                local enabled = #opts.fargs > 0 and table.concat(opts.fargs, ", ") or "defaults only"
                vim.notify("rust-analyzer features: " .. enabled)
            end, {
                nargs = "*",
                desc = "Set rust-analyzer cargo features; no arguments restores the defaults",
                complete = function(arg_lead)
                    local crate_dir = assert(vim.fs.root(0, "Cargo.toml"), "no Cargo.toml")
                    local manifest = vim.fs.joinpath(crate_dir, "Cargo.toml")
                    local command = { "cargo", "metadata", "--no-deps", "--offline", "--format-version=1" }
                    local metadata = vim.system(command, { text = true, cwd = crate_dir }):wait()
                    assert(metadata.code == 0, metadata.stderr)
                    local crate = assert(
                        vim.iter(vim.json.decode(metadata.stdout).packages):find(function(package)
                            return package.manifest_path == manifest
                        end),
                        "no package for " .. manifest
                    )
                    crate.features.default = nil
                    return vim.tbl_filter(function(name)
                        return vim.startswith(name, arg_lead)
                    end, vim.fn.sort(vim.tbl_keys(crate.features)))
                end,
            })
        end,
    },
    {
        "linux-cultist/venv-selector.nvim",
        dependencies = {
            "neovim/nvim-lspconfig",
            { "nvim-telescope/telescope.nvim", branch = "0.1.x", dependencies = { "nvim-lua/plenary.nvim" } },
        },
        ft = "python",
        keys = {
            { "<leader>cv", "<cmd>VenvSelect<cr>" },
        },
        opts = {},
    },
    {
        "stevearc/aerial.nvim",
        opts = {},
        -- Optional dependencies
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        config = function()
            require("aerial").setup({
                -- optionally use on_attach to set keymaps when aerial has attached to a buffer
                on_attach = function(bufnr)
                    -- Navigate Outline by aerial.nivm
                    vim.keymap.set(
                        "n",
                        "[o",
                        ":AerialPrev<CR>",
                        { buffer = bufnr, silent = true, noremap = true, desc = "Previous outline item" }
                    )
                    vim.keymap.set(
                        "n",
                        "]o",
                        ":AerialNext<CR>",
                        { buffer = bufnr, silent = true, noremap = true, desc = "Next Outline item" }
                    )
                end,
                layout = { default_direction = "prefer_left" },
                highlight_on_jump = false,
                -- Disable aerial on files with this many lines
                disable_max_lines = 50000000,
                -- Disable aerial on files this size or larger (in bytes)
                disable_max_size = 10000000,
                -- A list of all symbols to display. Set to false to display all symbols.
                -- This can be a filetype map (see :help aerial-filetype-map)
                -- To see all available values, see :help SymbolKind
                filter_kind = {
                    "Array",
                    "Class",
                    "Constructor",
                    "Enum",
                    "Event",
                    "Function",
                    "Interface",
                    "Key",
                    "Method",
                    "Module",
                    "Property",
                    "Struct",
                },
            })
        end,
    },
    {
        "LintaoAmons/scratch.nvim",
        event = "VeryLazy",
        dependencies = {
            { "ibhagwan/fzf-lua" }, --optional: if you want to use fzf-lua to pick scratch file. Recommended, since it will order the files by modification datetime desc. (require rg)
            -- { "nvim-telescope/telescope.nvim" }, -- optional: if you want to pick scratch file by telescope
            -- { "stevearc/dressing.nvim" }, -- optional: to have the same UI shown in the GIF
        },
        config = function()
            require("scratch").setup({
                scratch_file_dir = vim.fn.stdpath("cache") .. "/scratch.nvim", -- where your scratch files will be put
                window_cmd = "rightbelow vsplit", -- 'vsplit' | 'split' | 'edit' | 'tabedit' | 'rightbelow vsplit'
                use_telescope = true,
                -- fzf-lua is recommended, since it will order the files by modification datetime desc. (require rg)
                file_picker = "fzflua", -- "fzflua" | "telescope" | nil
                filetypes = { "py", "lua", "js", "sh", "ts" }, -- you can simply put filetype here
            })
        end,
    },
    {
        "folke/trouble.nvim",
        opts = {}, -- for default options, refer to the configuration section for custom setup.
        cmd = "Trouble",
        keys = {
            {
                "<leader>xx",
                "<cmd>Trouble diagnostics toggle<cr>",
                desc = "Diagnostics (Trouble)",
            },
            {
                "<leader>xX",
                "<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
                desc = "Buffer Diagnostics (Trouble)",
            },
            {
                "<leader>xs",
                "<cmd>Trouble symbols toggle focus=false<cr>",
                desc = "Symbols (Trouble)",
            },
            {
                "<leader>xl",
                "<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
                desc = "LSP Definitions / references / ... (Trouble)",
            },
            {
                "<leader>xL",
                "<cmd>Trouble loclist toggle<cr>",
                desc = "Location List (Trouble)",
            },
            {
                "<leader>xq",
                "<cmd>Trouble qflist toggle<cr>",
                desc = "Quickfix List (Trouble)",
            },
        },
    },
    {
        "Davidyz/inlayhint-filler.nvim",
    },
    {
        "andythigpen/nvim-coverage",
        version = "*",
        config = function()
            require("coverage").setup({
                auto_reload = true,
                load_coverage_cb = function(ftype)
                    vim.notify("Loaded " .. ftype .. " coverage")
                end,
            })
        end,
    },
    {
        "sakhnik/nvim-gdb",
    },
}
