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

vim.g.mapleader = " "
vim.opt.hidden = true
local map = vim.keymap.set
map({ "n", "i" }, "<C-s>", "<Cmd>update<CR>", { desc = "Save file" })
map("n", "<leader>s", "<Cmd>update<CR>", { desc = "Save file" })

-- Termux ships Neovim with a built-in plugin manager (0.12+).
if not vim.pack then
  vim.notify("Upgrade Neovim to 0.12+ for the project sidebar", vim.log.levels.WARN)
  return
end
local ok, err = pcall(vim.pack.add, {
  "https://github.com/Mofiqul/vscode.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/MunifTanjim/nui.nvim",
  "https://github.com/esmuellert/codediff.nvim",
}, { confirm = false })
if not ok then
  vim.notify(tostring(err), vim.log.levels.WARN)
  return
end

vim.opt.background = "dark"
vim.cmd.colorscheme("vscode")
vim.lsp.enable({ "bashls", "clangd", "lua_ls", "ruff", "ts_ls", "yamlls", "html", "cssls", "jsonls" })

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
require("nvim-tree").setup({
  hijack_directories = { enable = true, auto_open = false },
  view = {
    side = "left",
    width = function() return math.min(32, math.floor(vim.o.columns * 0.32)) end,
  },
  update_focused_file = { enable = true },
  actions = { open_file = { window_picker = { enable = false } } },
})
local tree = require("nvim-tree.api").tree
local function toggle_tree() tree.toggle({ find_file = true }) end
map("n", "<C-b>", toggle_tree, { desc = "Toggle explorer" })
map("n", "<leader>e", toggle_tree, { desc = "Toggle explorer" })
map("n", "<C-p>", "<Cmd>FzfLua files<CR>", { desc = "Quick open" })
map("n", "<leader>f", "<Cmd>FzfLua files<CR>", { desc = "Quick open" })
map("n", "<leader>/", "<Cmd>FzfLua live_grep<CR>", { desc = "Search project" })
map("n", "<leader>b", "<Cmd>FzfLua buffers<CR>", { desc = "Switch file" })

-- VSCode-style side-by-side diffs. It downloads an Android arm64 C library on first use.
map("n", "<leader>df", ":DiffFiles ", { desc = "Diff two files" })
map("n", "<leader>dg", "<Cmd>CodeDiff<CR>", { desc = "Git diff explorer" })
vim.api.nvim_create_user_command("DiffFiles", function(opts)
  if #opts.fargs ~= 2 then
    vim.notify("Usage: :DiffFiles file1 file2", vim.log.levels.ERROR)
    return
  end
  vim.cmd("CodeDiff file " .. table.concat(vim.tbl_map(vim.fn.fnameescape, opts.fargs), " "))
end, { nargs = "*", complete = "file", desc = "Diff two files" })

-- Open projects with a sidebar, but keep single-file edits full width.
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function(event)
    if vim.fn.isdirectory(event.file) == 1 then
      vim.api.nvim_set_current_dir(event.file)
      vim.bo.bufhidden = "wipe"
      vim.cmd.enew()
      tree.open()
    elseif vim.fn.argc() == 0 and vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) == "" and not vim.bo.modified then
      tree.open()
    end
  end,
})
