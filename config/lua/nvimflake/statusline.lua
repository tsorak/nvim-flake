-- Statusline: a standalone copy of NvChad's "default" statusline theme.
--   mode | file | git          lsp progress          diagnostics | lsp | cwd | pos

local M = {}

local sep_l, sep_r = "\u{e0b6}", "\u{e0bc}"

local modes = {
  ["n"] = { "NORMAL", "Normal" },
  ["no"] = { "NORMAL (no)", "Normal" },
  ["nov"] = { "NORMAL (nov)", "Normal" },
  ["noV"] = { "NORMAL (noV)", "Normal" },
  ["no\22"] = { "NORMAL", "Normal" },
  ["niI"] = { "NORMAL i", "Normal" },
  ["niR"] = { "NORMAL r", "Normal" },
  ["niV"] = { "NORMAL v", "Normal" },
  ["nt"] = { "NTERMINAL", "NTerminal" },
  ["ntT"] = { "NTERMINAL (ntT)", "NTerminal" },
  ["v"] = { "VISUAL", "Visual" },
  ["vs"] = { "V-CHAR (Ctrl O)", "Visual" },
  ["V"] = { "V-LINE", "Visual" },
  ["Vs"] = { "V-LINE", "Visual" },
  ["\22"] = { "V-BLOCK", "Visual" },
  ["\22s"] = { "V-BLOCK", "Visual" },
  ["i"] = { "INSERT", "Insert" },
  ["ic"] = { "INSERT", "Insert" },
  ["ix"] = { "INSERT", "Insert" },
  ["t"] = { "TERMINAL", "Terminal" },
  ["R"] = { "REPLACE", "Replace" },
  ["Rc"] = { "REPLACE (Rc)", "Replace" },
  ["Rx"] = { "REPLACEa (Rx)", "Replace" },
  ["Rv"] = { "V-REPLACE", "Replace" },
  ["Rvc"] = { "V-REPLACE (Rvc)", "Replace" },
  ["Rvx"] = { "V-REPLACE (Rvx)", "Replace" },
  ["s"] = { "SELECT", "Select" },
  ["S"] = { "S-LINE", "Select" },
  ["\19"] = { "S-BLOCK", "Select" },
  ["c"] = { "COMMAND", "Command" },
  ["cv"] = { "COMMAND", "Command" },
  ["ce"] = { "COMMAND", "Command" },
  ["cr"] = { "COMMAND", "Command" },
  ["r"] = { "PROMPT", "Confirm" },
  ["rm"] = { "MORE", "Confirm" },
  ["r?"] = { "CONFIRM", "Confirm" },
  ["x"] = { "CONFIRM", "Confirm" },
  ["!"] = { "SHELL", "Terminal" },
}

local lsp_msg = ""

local function stbuf()
  return vim.api.nvim_win_get_buf(vim.g.statusline_winid or 0)
end

local function is_active()
  return vim.api.nvim_get_current_win() == vim.g.statusline_winid
end

local function mode()
  if not is_active() then
    return ""
  end
  local m = modes[vim.api.nvim_get_mode().mode] or { "UNKNOWN", "Normal" }
  return "%#St_"
    .. m[2]
    .. "Mode# \u{e7c5} "
    .. m[1]
    .. "%#St_"
    .. m[2]
    .. "ModeSep#"
    .. sep_r
    .. "%#St_EmptySpace#"
    .. sep_r
end

local function file()
  local icon = "\u{f021a}"
  local path = vim.api.nvim_buf_get_name(stbuf())
  local name = (path == "" and "Empty") or path:match "([^/\\]+)[/\\]*$"
  if name ~= "Empty" then
    local ok, devicons = pcall(require, "nvim-web-devicons")
    if ok then
      icon = devicons.get_icon(name) or icon
    end
  end
  return "%#St_file# " .. icon .. " " .. name .. " " .. "%#St_file_sep#" .. sep_r
end

local function git()
  local b = vim.b[stbuf()]
  if not b.gitsigns_head or b.gitsigns_git_status then
    return ""
  end
  local s = b.gitsigns_status_dict
  local added = (s.added and s.added ~= 0) and ("  \u{f055} " .. s.added) or ""
  local changed = (s.changed and s.changed ~= 0) and ("  \u{f459} " .. s.changed) or ""
  local removed = (s.removed and s.removed ~= 0) and ("  \u{f146} " .. s.removed) or ""
  return "%#St_gitIcons# \u{ea68} " .. s.head .. added .. changed .. removed
end

local function progress()
  return "%#St_LspMsg#" .. (vim.o.columns < 120 and "" or lsp_msg)
end

local function diagnostics()
  local buf, sev = stbuf(), vim.diagnostic.severity
  local function count(s)
    return #vim.diagnostic.get(buf, { severity = s })
  end
  local function part(n, hl, icon)
    return n > 0 and ("%#" .. hl .. "#" .. icon .. " " .. n .. " ") or ""
  end
  return " "
    .. part(count(sev.ERROR), "St_lspError", "\u{f057}")
    .. part(count(sev.WARN), "St_lspWarning", "\u{f071}")
    .. part(count(sev.HINT), "St_lspHints", "\u{f06e9}")
    .. part(count(sev.INFO), "St_lspInfo", "\u{f02fc}")
end

local function lsp()
  for _, client in ipairs(vim.lsp.get_clients { bufnr = stbuf() }) do
    return "%#St_Lsp#" .. ((vim.o.columns > 100 and "   \u{f085} LSP ~ " .. client.name .. " ") or "   \u{f085} LSP ")
  end
  return ""
end

local function cwd()
  local name = vim.uv.cwd() or ""
  name = name:match "([^/\\]+)[/\\]*$" or name
  return vim.o.columns > 85 and ("%#St_cwd_sep#" .. sep_l .. "%#St_cwd_icon#\u{f024b} %#St_cwd_text# " .. name .. " ")
    or ""
end

local cursor = "%#St_pos_sep#" .. sep_l .. "%#St_pos_icon#\u{e612} %#St_pos_text# %l/%v "

function M.render()
  return table.concat {
    mode(),
    file(),
    git(),
    "%=",
    progress(),
    "%=",
    diagnostics(),
    lsp(),
    cwd(),
    cursor,
  }
end

function M.setup()
  vim.o.statusline = "%!v:lua.require('nvimflake.statusline').render()"

  local spinners = {
    "\u{f10c}",
    "\u{f0a9e}",
    "\u{f0a9f}",
    "\u{f0aa0}",
    "\u{f0aa1}",
    "\u{f0aa2}",
    "\u{f0aa3}",
    "\u{f0aa4}",
    "\u{f0aa5}",
    "\u{f058}",
  }
  vim.api.nvim_create_autocmd("LspProgress", {
    pattern = { "begin", "report", "end" },
    callback = function(args)
      if not args.data or not args.data.params then
        return
      end
      local data = args.data.params.value
      local pct = ""
      if data.percentage then
        local idx = math.max(1, math.floor(data.percentage / 10))
        pct = spinners[idx] .. " " .. data.percentage .. "%% "
      end
      local loaded = data.message and data.message:match "^(%d+/%d+)" or ""
      lsp_msg = data.kind == "end" and "" or (pct .. (data.title or "") .. " " .. loaded)
      vim.cmd.redrawstatus()
    end,
  })
end

return M
