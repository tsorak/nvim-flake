-- Terminals: new split terminals and toggleable split/float terminals,
-- behaving like NvChad's term module.

local M = {}
local api = vim.api

local sizes = { sp = 0.3, vsp = 0.2 }
local float = { relative = "editor", row = 0.3, col = 0.25, width = 0.5, height = 0.4, border = "single" }
local terms = {} -- id -> { buf, win }

local function open_win(buf, pos)
  if pos == "float" then
    api.nvim_open_win(buf, true, {
      relative = float.relative,
      border = float.border,
      row = math.ceil(float.row * vim.o.lines),
      col = math.ceil(float.col * vim.o.columns),
      width = math.ceil(float.width * vim.o.columns),
      height = math.ceil(float.height * vim.o.lines),
    })
  else
    vim.cmd(pos)
    if pos == "sp" then
      api.nvim_win_set_height(0, math.floor(vim.o.lines * sizes.sp))
    else
      api.nvim_win_set_width(0, math.floor(vim.o.columns * sizes.vsp))
    end
    api.nvim_win_set_buf(0, buf)
  end

  local win = api.nvim_get_current_win()
  vim.wo[win].number = false
  vim.wo[win].relativenumber = false
  vim.bo[buf].buflisted = false
  vim.cmd "startinsert"
  return win
end

local function spawn(pos)
  local buf = api.nvim_create_buf(false, true)
  local win = open_win(buf, pos)
  vim.fn.jobstart({ vim.o.shell }, { term = true })
  vim.bo[buf].filetype = "NvTerm_" .. pos
  return buf, win
end

--- Open a new terminal in a split (`pos` = "sp" | "vsp").
function M.new(pos)
  spawn(pos)
end

--- Toggle a persistent terminal identified by `id`.
function M.toggle(pos, id)
  local t = terms[id]
  if t and api.nvim_buf_is_valid(t.buf) then
    local win = vim.fn.bufwinid(t.buf)
    if win ~= -1 then
      api.nvim_win_close(win, true)
    else
      t.win = open_win(t.buf, pos)
    end
    return
  end
  local buf, win = spawn(pos)
  terms[id] = { buf = buf, win = win }
end

api.nvim_create_autocmd("TermClose", {
  callback = function(args)
    for id, t in pairs(terms) do
      if t.buf == args.buf then
        terms[id] = nil
      end
    end
  end,
})

return M
