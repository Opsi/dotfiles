vim.g.mapleader = " "
vim.g.maplocalleader = " "

local keymap = vim.keymap -- for conciseness

-- clear highlights on search when pressing <Esc> in normal mode
keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- increment/decrement numbers
keymap.set("n", "<leader>+", "<C-a>", { desc = "Increment number" }) -- increment
keymap.set("n", "<leader>-", "<C-x>", { desc = "Decrement number" }) -- decrement

-- move lines in normal mode
vim.keymap.set("n", "<C-Down>", ":m .+1<CR>==", { desc = "Move line down" })
vim.keymap.set("n", "<C-Up>", ":m .-2<CR>==", { desc = "Move line up" })
-- move lines in visual mode
vim.keymap.set("v", "<C-Down>", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("v", "<C-Up>", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- window management
-- use CTRL+<hjkl> to switch between windows
keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

-- make the umlauts useful
keymap.set("n", "ö", ":")

-- Select all
keymap.set("n", "<C-a>", "gg<S-v>G")

-- disable "jumpy" default behaviour when pressing Shift-Down/Up
-- now we just jump 5 lines
vim.keymap.set({ "n", "v", "i" }, "<S-Down>", "5j")
vim.keymap.set({ "n", "v", "i" }, "<S-Up>", "5k")

-- Substitute visual selection
vim.keymap.set("v", "<C-r>", function()
  -- Yank current visual selection into the unnamed register
  vim.cmd('normal! "vy')
  -- Get the content of the register
  local text = vim.fn.getreg("v")
  -- Escape special characters for use in a vim search pattern
  local escaped_text = vim.fn.escape(text, "/\\^$*.[ ]")
  -- Prepare the command line: :%s/TEXT//g
  -- The <lt>left> sequence moves the cursor back between the slashes
  local command = ":%s/" .. escaped_text .. "//g<left><left>"
  -- Feed the keys to Neovim
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(command, true, false, true), "n", false)
end, { desc = "Search and replace selection without junk characters" })
