-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

local opt = vim.opt

-- show line number of cursor line and relative numbers for all others
opt.relativenumber = true
opt.number = true

-- tabs & indentation
opt.tabstop = 2 -- visualizes tabs as 1-2 columns (depending on position)
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.expandtab = true -- expand tab to spaces
opt.softtabstop = 2 -- tab and backspace edit two spaces of indentation
opt.smartindent = true -- adds basic C-style automatic indentation, such as increasing indentation after "{"

-- Enable break indent
opt.breakindent = true

-- search settings
opt.ignorecase = true -- ignore case when searching
opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive

-- Show which line your cursor is on
opt.cursorline = true

opt.background = "dark" -- colorschemes that can be light or dark will be made dark
opt.signcolumn = "yes" -- show sign column so that text doesn't shift

-- clipboard
opt.clipboard:append("unnamedplus") -- use system clipboard as default register

-- split windows
opt.splitright = true -- split vertical window to the right
opt.splitbelow = true -- split horizontal window to the bottom

--TODO: The following segments are conflicting and I have not settled on my preferred one
--NOTE: This is from kickstart.nvim
-- Decrease update time
opt.updatetime = 250

-- NOTE: This is from https://www.youtube.com/watch?v=6pAG3BHurdM&t=4263s
-- turn off swapfile
-- opt.swapfile = false

-- Minimal number of screen lines to keep above and below the cursor.
opt.scrolloff = 10

-- Hide Neovim's built-in mode message
opt.showmode = false

-- Save undo history
opt.undofile = true

-- Decrease mapped sequence wait time
opt.timeoutlen = 300

-- allow cursor to wrap to next/prev line with arrows
opt.whichwrap = "<,>,[,],b,s"

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
--
--  Notice listchars is set using `vim.opt` instead of `vim.o`.
--  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
--   See `:help lua-options`
--   and `:help lua-options-guide`
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
-- filler for deleted lines in diff mode (default "-")
opt.fillchars:append({ diff = "╱" })

-- Preview substitutions live, as you type!
opt.inccommand = "split"

-- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
-- instead raise a dialog asking if you wish to save the current file(s)
-- See `:help 'confirm'`
opt.confirm = true

-- default border for all floating windows (hover, diagnostics, completion, ...)
opt.winborder = "rounded"

-- folding (builtin): treesitter folds by default, LSP folds when the server supports it (see lsp.lua)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldtext = "" -- show the folded line with its syntax highlighting
opt.foldcolumn = "1"
opt.foldlevel = 99
opt.foldlevelstart = 99

-- don't continue comments on o/O (ftplugins reset formatoptions, so use FileType)
vim.api.nvim_create_autocmd("FileType", {
  desc = "Don't continue comments on o/O",
  group = vim.api.nvim_create_augroup("no-comment-continuation", { clear = true }),
  callback = function()
    vim.opt_local.formatoptions:remove("o")
  end,
})

-- Highlight when yanking (copying) text
--  See `:help vim.hl.on_yank()`
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})
