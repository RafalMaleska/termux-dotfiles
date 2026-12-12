vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.expandtab = true
vim.opt.shiftwidth = 2
vim.opt.tabstop = 2
vim.opt.smartindent = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.termguicolors = true
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sync yank/paste with Android desktop clipboard (requires Termux:API app + termux-api pkg)
if vim.fn.executable("termux-clipboard-set") == 1 then
  vim.opt.clipboard = "unnamedplus"
end

-- Keep undo history even after closing and reopening a file
vim.opt.undofile = true

-- Keep recovery files in Neovim's state directory if Android kills the app.
vim.opt.swapfile = true

vim.opt.scrolloff = 3

-- Highlight the line your cursor is currently on
vim.opt.cursorline = true

-- Always show the sign column (prevents screen jitter from git/error icons)
vim.opt.signcolumn = "yes"

-- Faster cursor hold events and key sequence timeouts (great for Termux)
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400
