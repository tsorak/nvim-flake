local o, opt, g = vim.o, vim.opt, vim.g

-------------------------------------------------------- NvChad's defaults --

o.laststatus = 3
o.showmode = false

o.cursorline = true
o.cursorlineopt = "number"

-- Indenting (vim-sleuth adjusts per file)
o.expandtab = true
o.shiftwidth = 2
o.smartindent = true
o.tabstop = 2
o.softtabstop = 2

opt.fillchars = { eob = " " }
o.mouse = "a"

o.numberwidth = 2
o.ruler = false

-- disable nvim intro
opt.shortmess:append "sI"

o.splitbelow = true
o.splitright = true

-- go to previous/next line with h,l,left arrow and right arrow
-- when cursor reaches end/beginning of line
opt.whichwrap:append "<>[]hl"

-- disable some default providers
g.loaded_node_provider = 0
g.loaded_python3_provider = 0
g.loaded_perl_provider = 0
g.loaded_ruby_provider = 0

------------------------------------------------------------------ my own --

o.termguicolors = true

o.clipboard = "unnamedplus"
o.breakindent = true
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.hlsearch = true

o.updatetime = 250
o.timeoutlen = 300

o.relativenumber = true
o.number = true
o.signcolumn = "yes"
