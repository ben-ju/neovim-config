vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt
opt.termguicolors = true
opt.background = "light"
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.wrap = false
opt.scrolloff = 5
opt.sidescrolloff = 5
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.ignorecase = true
opt.smartcase = true
opt.splitbelow = true
opt.splitright = true
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400
opt.completeopt = "menu,menuone,noselect"
opt.laststatus = 3
opt.showmode = false
opt.showtabline = 0
opt.winborder = "single"
opt.mouse = "a"
opt.confirm = true
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.fillchars = { eob = " " }

vim.diagnostic.config({
  virtual_text = { current_line = false, severity = { min = vim.diagnostic.severity.WARN } },
  underline = true,
  severity_sort = true,
  update_in_insert = false,
  float = { source = true },
  signs = { text = { "E", "W", "I", "H" } },
})

vim.filetype.add({ pattern = { [".*%.blade%.php"] = "blade" } })
