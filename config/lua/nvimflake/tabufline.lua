-- Tabufline: per-tab buffer list in the tabline, with NvChad's look and
-- behaviour (file tree offset, close buttons, modified dots, tab buttons).

local M = {}
local api = vim.api
local cur_buf = api.nvim_get_current_buf
local bufwidth = 21
local tree_ft = "NvimTree"

------------------------------------------------------------ buffer actions --

local function buf_index(bufnr)
  for i, nr in ipairs(vim.t.bufs or {}) do
    if nr == bufnr then
      return i
    end
  end
end

function M.next()
  local bufs, i = vim.t.bufs or {}, buf_index(cur_buf())
  if #bufs == 0 then
    return
  end
  api.nvim_set_current_buf(not i and bufs[1] or (i == #bufs and bufs[1]) or bufs[i + 1])
end

function M.prev()
  local bufs, i = vim.t.bufs or {}, buf_index(cur_buf())
  if #bufs == 0 then
    return
  end
  api.nvim_set_current_buf(not i and bufs[1] or (i == 1 and bufs[#bufs]) or bufs[i - 1])
end

function M.close_buffer(bufnr)
  bufnr = (bufnr and bufnr ~= 0) and bufnr or cur_buf()

  if vim.bo[bufnr].buftype == "terminal" then
    vim.cmd(vim.bo.buflisted and "set nobl | enew" or "hide")
  else
    local idx = buf_index(bufnr)
    local bufhidden = vim.bo.bufhidden
    local bufs = vim.t.bufs or {}

    if api.nvim_win_get_config(0).zindex then -- floating window
      vim.cmd "bw"
      return
    elseif idx and #bufs > 1 then
      vim.cmd("b" .. bufs[idx + (idx == #bufs and -1 or 1)])
    elseif not vim.bo.buflisted then
      local tmp = bufs[1]
      if tmp then
        local win = vim.fn.bufwinid(tmp)
        api.nvim_set_current_win(win ~= -1 and win or 0)
        api.nvim_set_current_buf(tmp)
      end
      vim.cmd("bw" .. bufnr)
      return
    else
      vim.cmd "enew"
    end

    if bufhidden ~= "delete" then
      vim.cmd("confirm bd" .. bufnr)
    end
  end

  vim.cmd "redrawtabline"
end

function M.close_all()
  for _, buf in ipairs(vim.t.bufs or {}) do
    M.close_buffer(buf)
  end
end

function M.goto_buf(bufnr)
  if vim.wo.winfixbuf then
    for _, win in ipairs(api.nvim_list_wins()) do
      if vim.bo[api.nvim_win_get_buf(win)].buflisted and not vim.wo[win].winfixbuf then
        api.nvim_set_current_win(win)
        break
      end
    end
  end
  api.nvim_set_current_buf(bufnr)
end

------------------------------------------------------------------ rendering --

local function txt(str, hl)
  return "%#Tb" .. hl .. "#" .. (str or "")
end

local function btn(str, hl, func, arg)
  return "%" .. (arg or "") .. "@v:lua.NvimflakeTb" .. func .. "@" .. (hl and txt(str, hl) or str) .. "%X"
end

-- click handlers (tabline %@ needs a global function)
_G.NvimflakeTbGoToBuf = function(nr)
  M.goto_buf(nr)
end
_G.NvimflakeTbKillBuf = function(nr)
  M.close_buffer(nr)
end
_G.NvimflakeTbNewTab = function()
  vim.cmd "tabnew"
end
_G.NvimflakeTbGotoTab = function(nr)
  vim.cmd(nr .. "tabnext")
end
_G.NvimflakeTbCloseAll = function()
  M.close_all()
end

local function basename(path)
  return path:match "([^/\\]+)[/\\]*$"
end

-- highlight group with fg from `group` and bg from Tb<state>
local function mixed_hl(group, state)
  local name = group .. state
  local fg = api.nvim_get_hl(0, { name = group, link = false }).fg
  local bg = api.nvim_get_hl(0, { name = "Tb" .. state }).bg
  api.nvim_set_hl(0, name, { fg = fg, bg = bg })
  return "%#" .. name .. "#"
end

local function unique_name(name, index)
  for i, nr in ipairs(vim.t.bufs) do
    if i ~= index and basename(api.nvim_buf_get_name(nr)) == name then
      return vim.fn.fnamemodify(api.nvim_buf_get_name(vim.t.bufs[index]), ":h:t") .. "/" .. name
    end
  end
end

local function style_buf(nr, i)
  local is_cur = cur_buf() == nr
  local state = "BufO" .. (is_cur and "n" or "ff")
  local icon, icon_hl = "\u{f021a} ", mixed_hl("DevIconDefault", state)

  local name = basename(api.nvim_buf_get_name(nr))
  name = name and (unique_name(name, i) or name) or " No Name "

  if name ~= " No Name " then
    local devicon, devicon_hl = require("nvim-web-devicons").get_icon(name)
    if devicon then
      icon, icon_hl = " " .. devicon .. " ", mixed_hl(devicon_hl, state)
    end
  end

  local pad = math.floor((bufwidth - #name - 5) / 2)
  pad = pad <= 0 and 1 or pad
  local maxlen = bufwidth - 5
  name = name:sub(1, maxlen - 2) .. (#name > maxlen and ".." or "")
  name = string.rep(" ", pad - 1) .. icon_hl .. icon .. txt(name, state) .. string.rep(" ", pad - 1)

  local close = btn(" \u{f0156} ", nil, "KillBuf", nr)
  if is_cur then
    close = vim.bo[0].modified and txt(" \u{f444} ", "BufOnModified") or txt(close, "BufOnClose")
  else
    close = vim.bo[nr].modified and txt(" \u{f444} ", "BufOffModified") or txt(close, "BufOffClose")
  end

  return txt(btn(name, nil, "GoToBuf", nr) .. close, state)
end

local function tree_offset()
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    if vim.bo[api.nvim_win_get_buf(win)].ft == tree_ft then
      local w = api.nvim_win_get_width(win)
      return "%#NvimTreeNormal#" .. string.rep(" ", w) .. "%#NvimTreeWinSeparator#" .. "\u{2502}"
    end
  end
  return ""
end

local function tabs()
  local n = vim.fn.tabpagenr "$"
  if n <= 1 then
    return ""
  end
  local out = btn(" \u{f0415} ", "TabNewBtn", "NewTab") .. txt(" TABS ", "TabTitle")
  for nr = 1, n do
    out = out .. btn(" " .. nr .. " ", "TabO" .. (nr == vim.fn.tabpagenr() and "n" or "ff"), "GotoTab", nr)
  end
  return out
end

local function buttons()
  return btn(" \u{f0156} ", "CloseAllBufsBtn", "CloseAll")
end

function M.render()
  local offset, right = tree_offset(), tabs() .. buttons()
  local used = api.nvim_eval_statusline(offset .. right, { use_tabline = true }).width
  local space = vim.o.columns - used

  vim.t.bufs = vim.tbl_filter(api.nvim_buf_is_valid, vim.t.bufs or {})
  local out, has_cur = {}, false
  for i, nr in ipairs(vim.t.bufs) do
    if (#out + 1) * bufwidth > space then
      if has_cur then
        break
      end
      table.remove(out, 1)
    end
    has_cur = has_cur or cur_buf() == nr
    table.insert(out, style_buf(nr, i))
  end

  return offset .. table.concat(out) .. txt("%=", "Fill") .. right
end

---------------------------------------------------------------------- setup --

function M.setup()
  local autocmd = api.nvim_create_autocmd
  local group = api.nvim_create_augroup("NvimflakeTabufline", {})

  vim.t.bufs = vim.t.bufs
    or vim.tbl_filter(function(buf)
      return vim.fn.buflisted(buf) == 1
    end, api.nvim_list_bufs())

  -- track listed buffers per tab
  autocmd({ "BufAdd", "BufEnter", "TabNew" }, {
    group = group,
    callback = function(args)
      local bufs = vim.t.bufs
      local is_cur = cur_buf() == args.buf

      if bufs == nil then
        bufs = is_cur and {} or { args.buf }
      elseif
        not vim.tbl_contains(bufs, args.buf)
        and (args.event == "BufEnter" or not is_cur or vim.bo[args.buf].buflisted)
        and api.nvim_buf_is_valid(args.buf)
        and vim.bo[args.buf].buflisted
      then
        table.insert(bufs, args.buf)
      end

      -- drop the initial empty, unmodified buffer once a real one appears
      if args.event == "BufAdd" and bufs[1] then
        if #api.nvim_buf_get_name(bufs[1]) == 0 and not vim.bo[bufs[1]].modified then
          table.remove(bufs, 1)
        end
      end

      vim.t.bufs = bufs
    end,
  })

  autocmd("BufDelete", {
    group = group,
    callback = function(args)
      for _, tab in ipairs(api.nvim_list_tabpages()) do
        local bufs = vim.t[tab].bufs
        if bufs then
          for i, nr in ipairs(bufs) do
            if nr == args.buf then
              table.remove(bufs, i)
              vim.t[tab].bufs = bufs
              break
            end
          end
        end
      end
    end,
  })

  autocmd("FileType", {
    group = group,
    pattern = "qf",
    callback = function()
      vim.opt_local.buflisted = false
    end,
  })

  -- only show the tabline once there are 2+ buffers or tabs
  autocmd({ "BufNew", "BufNewFile", "BufRead", "TabEnter", "TermOpen" }, {
    group = api.nvim_create_augroup("NvimflakeTabuflineShow", {}),
    callback = function()
      if #vim.fn.getbufinfo { buflisted = 1 } >= 2 or #api.nvim_list_tabpages() >= 2 then
        vim.o.showtabline = 2
        vim.o.tabline = "%!v:lua.require('nvimflake.tabufline').render()"
        api.nvim_del_augroup_by_name "NvimflakeTabuflineShow"
      end
    end,
  })
end

return M
