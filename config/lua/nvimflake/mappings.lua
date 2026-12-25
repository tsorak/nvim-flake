local map = vim.keymap.set

----------------------------------------------------------------------------
-- NvChad's default mappings (minus NvimTreeToggle, theme picker, cheatsheet)
----------------------------------------------------------------------------

map("i", "<C-b>", "<ESC>^i", { desc = "move beginning of line" })
map("i", "<C-e>", "<End>", { desc = "move end of line" })
map("i", "<C-h>", "<Left>", { desc = "move left" })
map("i", "<C-l>", "<Right>", { desc = "move right" })
map("i", "<C-j>", "<Down>", { desc = "move down" })
map("i", "<C-k>", "<Up>", { desc = "move up" })

map("n", "<C-h>", "<C-w>h", { desc = "switch window left" })
map("n", "<C-l>", "<C-w>l", { desc = "switch window right" })
map("n", "<C-j>", "<C-w>j", { desc = "switch window down" })
map("n", "<C-k>", "<C-w>k", { desc = "switch window up" })

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "general clear highlights" })
map("n", "<C-c>", "<cmd>%y+<CR>", { desc = "general copy whole file" })

map("n", "<leader>n", "<cmd>set nu!<CR>", { desc = "toggle line number" })
map("n", "<leader>rn", "<cmd>set rnu!<CR>", { desc = "toggle relative number" })
map("n", "<leader>ch", "<cmd>Telescope keymaps<CR>", { desc = "telescope keymaps (cheatsheet)" })

map({ "n", "x" }, "<leader>fm", function()
  require("conform").format { lsp_fallback = true }
end, { desc = "general format file" })

map("n", "<leader>ds", vim.diagnostic.setloclist, { desc = "LSP diagnostic loclist" })

-- tabufline
map("n", "<leader>b", "<cmd>enew<CR>", { desc = "buffer new" })
map("n", "<tab>", function() require("nvimflake.tabufline").next() end, { desc = "buffer goto next" })
map("n", "<S-tab>", function() require("nvimflake.tabufline").prev() end, { desc = "buffer goto prev" })
map("n", "<leader>x", function() require("nvimflake.tabufline").close_buffer() end, { desc = "buffer close" })

-- comment
map("n", "<leader>/", "gcc", { desc = "toggle comment", remap = true })
map("v", "<leader>/", "gc", { desc = "toggle comment", remap = true })

-- telescope
map("n", "<leader>fw", "<cmd>Telescope live_grep<CR>", { desc = "telescope live grep" })
map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "telescope find buffers" })
map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "telescope help page" })
map("n", "<leader>ma", "<cmd>Telescope marks<CR>", { desc = "telescope find marks" })
map("n", "<leader>fo", "<cmd>Telescope oldfiles<CR>", { desc = "telescope find oldfiles" })
map("n", "<leader>fz", "<cmd>Telescope current_buffer_fuzzy_find<CR>", { desc = "telescope find in current buffer" })
map("n", "<leader>cm", "<cmd>Telescope git_commits<CR>", { desc = "telescope git commits" })
map("n", "<leader>gt", "<cmd>Telescope git_status<CR>", { desc = "telescope git status" })
map("n", "<leader>ff", "<cmd>Telescope find_files<cr>", { desc = "telescope find files" })
map(
  "n",
  "<leader>fa",
  "<cmd>Telescope find_files follow=true no_ignore=true hidden=true<CR>",
  { desc = "telescope find all files" }
)

-- terminal
map("t", "<C-x>", "<C-\\><C-N>", { desc = "terminal escape terminal mode" })
map("n", "<leader>h", function() require("nvimflake.term").new "sp" end, { desc = "terminal new horizontal term" })
map("n", "<leader>v", function() require("nvimflake.term").new "vsp" end, { desc = "terminal new vertical term" })
map({ "n", "t" }, "<A-v>", function() require("nvimflake.term").toggle("vsp", "vtoggleTerm") end, { desc = "terminal toggleable vertical term" })
map({ "n", "t" }, "<A-h>", function() require("nvimflake.term").toggle("sp", "htoggleTerm") end, { desc = "terminal toggleable horizontal term" })
map({ "n", "t" }, "<A-i>", function() require("nvimflake.term").toggle("float", "floatTerm") end, { desc = "terminal toggle floating term" })

-- whichkey
map("n", "<leader>wK", "<cmd>WhichKey <CR>", { desc = "whichkey all keymaps" })
map("n", "<leader>wk", function()
  vim.cmd("WhichKey " .. vim.fn.input "WhichKey: ")
end, { desc = "whichkey query lookup" })

----------------------------------------------------------------------------
-- My mappings
----------------------------------------------------------------------------

local n = function(key, action, desc)
  map("n", key, action, { desc = desc })
end
local v = function(key, action, desc)
  map("v", key, action, { desc = desc })
end
local i = function(key, action)
  map("i", key, action)
end
local t = function(key, action, desc)
  map("t", key, action, { desc = desc })
end

local function sim_input(str)
  local fmt = vim.api.nvim_replace_termcodes(str, true, false, true)
  vim.schedule(function()
    vim.api.nvim_feedkeys(fmt, "t", true)
  end)
end

n(";", ":", "CMD enter command mode")
i("jj", "<ESC>")

-- LSP
n("gh", function() vim.lsp.buf.hover() end, 'Get symbol info')
n('<leader>a', vim.lsp.buf.code_action, 'Code Action')
n('gr', require('telescope.builtin').lsp_references, 'Symbol References')
n('<leader>e', vim.diagnostic.open_float, 'Error')
n("<leader>l", function() sim_input("o<Esc>O") end, 'Add newline padding')

-- Navigation
n('J', "}", 'Next paragraph')
n('K', "{", 'Previous paragraph')
n('Ä', function() vim.diagnostic.jump { count = 1 } end, 'Next error')
n('Å', function() vim.diagnostic.jump { count = -1 } end, 'Previous error')
v('J', "}", 'Next paragraph')
v('K', "{", 'Previous paragraph')

n('<C-a>', '<C-w>')
n('<C-M-l>', ':vertical resize -2<CR>')
n('<C-M-h>', ':vertical resize +2<CR>')
n('<C-M-j>', ':resize +2<CR>')
n('<C-M-k>', ':resize -2<CR>')

-- terminal
t('<Esc>', [[<C-\><C-n>]])

-- Save
local function save_and_format()
  vim.lsp.buf.format()
  vim.cmd("write")

  -- Formatting scrolls all the way up, keeping the cursor at the bottom,
  -- run 'zz' to center instead.
  sim_input("zz")
end
n('<C-s>', function() vim.cmd("write") end, 'Write buffer')
n('<C-S-s>', save_and_format, 'Write buffer')
i('<C-S-s>', function()
  sim_input("<Esc>")
  save_and_format()
  sim_input("a")
end)

-- Window stuff
n('<C-q>', ":q<cr>", 'Close window')
n('<leader><leader>', ":Telescope find_files<cr>", 'Find Files')
n('§', ":NvimTreeToggle<cr>", 'Toggle File Tree')
n('<C-p>', require('telescope.builtin').oldfiles, 'Recently Opened files')

-- move lines
local moveline = require("moveline")
n("<M-k>", moveline.up, "Move line up")
n("<M-j>", moveline.down, "Move line down")
v("<M-k>", moveline.block_up, "Move block up")
v("<M-j>", moveline.block_down, "Move block down")

local tabufline = require("nvimflake.tabufline")
-- Buffers
n("<S-l>", function() tabufline.next() end, "Next buffer")
n("<S-h>", function() tabufline.prev() end, "Previous buffer")
n("<A-q>", function() tabufline.close_buffer() end, "Close buffer")
n("<A-w>", function() tabufline.close_buffer() end, "Close buffer")

-- Comment
map("n", "C", "gcc", { desc = "Toggle Comment", remap = true })
map("v", "C", "gc", { desc = "Toggle Comment", remap = true })

-- Git (gitsigns) -- all under <leader>g (NvChad keeps <leader>gt = git status)
local function gs() return require("gitsigns") end
-- Visual range: line(".") = cursor end, line("v") = other end of selection.
local function vrange() return { vim.fn.line ".", vim.fn.line "v" } end

n("<leader>gs", function() gs().stage_hunk() end, "Git stage hunk")
v("<leader>gs", function() gs().stage_hunk(vrange()) end, "Git stage selected lines")
n("<leader>gr", function() gs().reset_hunk() end, "Git reset hunk")
v("<leader>gr", function() gs().reset_hunk(vrange()) end, "Git reset selected lines")
n("<leader>gS", function() gs().stage_buffer() end, "Git stage buffer")
n("<leader>gR", function() gs().reset_buffer() end, "Git reset buffer")
n("<leader>gu", function() gs().undo_stage_hunk() end, "Git undo stage hunk")
n("<leader>gp", function() gs().preview_hunk() end, "Git preview hunk")
n("<leader>gb", function() gs().blame_line { full = true } end, "Git blame line")
n("<leader>gB", function() gs().toggle_current_line_blame() end, "Git toggle line blame")
n("<leader>gd", function() gs().diffthis() end, "Git diff this")
n("<leader>gn", function() gs().nav_hunk "next" end, "Git next hunk")
n("<leader>gN", function() gs().nav_hunk "prev" end, "Git prev hunk")
n("<S-M-j>", function() gs().nav_hunk "next" end, "Git next hunk")
n("<S-M-k>", function() gs().nav_hunk "prev" end, "Git previous hunk")
