local options = {
    -- Base settings
    fileformats = "unix,mac,dos",
    swapfile = false,
    wrap = false,
    number = true,
    relativenumber = true,
    cursorline = true,
    undofile = true,
    updatetime = 300,
    -- Scroll
    scrolloff = 4,
    sidescrolloff = 8,
    -- Tab, indent
    expandtab = true,
    smartindent = true,
    tabstop = 4,
    shiftwidth = 0, -- Use tabstop value
    -- Case sensitive search. \C to disable it
    ignorecase = true,
    smartcase = true,
    -- Clipboard
    clipboard = "unnamedplus",
    -- Always show signcolumn to avoid flicking while debugging
    signcolumn = "yes:1",
    -- Limit max number of completion items
    pumheight = 12,
    -- Border of floating windows, such as the completion menu
    winborder = "rounded",
    splitright = true,
    -- Fold
    foldmethod = "expr",
    foldexpr = "v:lua.vim.treesitter.foldexpr()",
    foldlevel = 99,
    foldlevelstart = 99,
    -- syntax
    synmaxcol = 300,
}

for k, v in pairs(options) do
    vim.opt[k] = v
end
