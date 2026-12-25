-- The "radium" theme, standalone. Palette and highlight mapping follow the
-- base46 radium theme NvChad used, so the editor looks the same without it.

local M = {}

-- stylua: ignore
M.c = {
  white = "#d4d4d5", darker_black = "#0a0d11", black = "#101317", black2 = "#191d22",
  one_bg = "#212428", one_bg2 = "#292c30", one_bg3 = "#33363a", grey = "#3e4145",
  grey_fg = "#45484c", grey_fg2 = "#4a4d51", light_grey = "#525559", red = "#f87070",
  baby_pink = "#ff8e8e", pink = "#ffa7a7", line = "#30303a", green = "#37d99e",
  vibrant_green = "#79dcaa", blue = "#7ab0df", nord_blue = "#87bdec", yellow = "#ffe59e",
  sun = "#ffeda6", purple = "#c397d8", dark_purple = "#b68acb", teal = "#63b3ad",
  orange = "#f0a988", cyan = "#50cad2", statusline_bg = "#15191e", lightbg = "#24282d",
  pmenu_bg = "#3bdda2", folder_bg = "#5fb0fc",
}

-- stylua: ignore
M.b = {
  base00 = "#101317", base01 = "#1a1d21", base02 = "#23262a", base03 = "#2b2e32",
  base04 = "#323539", base05 = "#c5c5c6", base06 = "#cbcbcc", base07 = "#d4d4d5",
  base08 = "#37d99e", base09 = "#f0a988", base0A = "#e5d487", base0B = "#e87979",
  base0C = "#37d99e", base0D = "#5fb0fc", base0E = "#c397d8", base0F = "#e87979",
}

---------------------------------------------------------------- color math --

local function hex2rgb(hex)
  return tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
end

local function rgb2hex(r, g, b)
  local function clamp(x)
    return math.max(0, math.min(255, math.floor(x + 0.5)))
  end
  return string.format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
end

--- Blend `a` towards `b` by `pct` percent.
local function mix(a, b, pct)
  local s = pct / 100
  local r1, g1, b1 = hex2rgb(a)
  local r2, g2, b2 = hex2rgb(b)
  return rgb2hex(r1 * (1 - s) + r2 * s, g1 * (1 - s) + g2 * s, b1 * (1 - s) + b2 * s)
end

--- Shift HSL lightness by `pct` percentage points.
local function lighten(hex, pct)
  local r, g, b = hex2rgb(hex)
  r, g, b = r / 255, g / 255, b / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local h, s, l = 0, 0, (max + min) / 2
  if max ~= min then
    local d = max - min
    s = l > 0.5 and d / (2 - max - min) or d / (max + min)
    if max == r then
      h = (g - b) / d + (g < b and 6 or 0)
    elseif max == g then
      h = (b - r) / d + 2
    else
      h = (r - g) / d + 4
    end
    h = h / 6
  end
  l = math.max(0, math.min(1, l + pct / 100))
  if s == 0 then
    return rgb2hex(l * 255, l * 255, l * 255)
  end
  local function hue(p, q, t)
    if t < 0 then
      t = t + 1
    end
    if t > 1 then
      t = t - 1
    end
    if t < 1 / 6 then
      return p + (q - p) * 6 * t
    end
    if t < 1 / 2 then
      return q
    end
    if t < 2 / 3 then
      return p + (q - p) * (2 / 3 - t) * 6
    end
    return p
  end
  local q = l < 0.5 and l * (1 + s) or l + s - l * s
  local p = 2 * l - q
  return rgb2hex(hue(p, q, h + 1 / 3) * 255, hue(p, q, h) * 255, hue(p, q, h - 1 / 3) * 255)
end

----------------------------------------------------------------- highlights --

local function groups()
  local c, b = M.c, M.b
  local stl_bg = c.statusline_bg
  local stl_grey = lighten(c.light_grey, 8)

  -- stylua: ignore
  local hl = {
    -- editor
    Normal = { fg = b.base05, bg = b.base00 },
    Added = { fg = c.green }, Removed = { fg = c.red }, Changed = { fg = c.yellow },
    MatchWord = { bg = c.grey, fg = c.white }, MatchParen = { link = "MatchWord" },
    Pmenu = { bg = c.one_bg }, PmenuSbar = { bg = c.one_bg },
    PmenuSel = { bg = c.pmenu_bg, fg = c.black }, PmenuThumb = { bg = c.grey },
    Comment = { fg = c.light_grey },
    CursorLineNr = { fg = c.white }, LineNr = { fg = c.grey },
    FloatBorder = { fg = c.blue }, FloatTitle = { fg = c.white, bg = c.grey },
    NormalFloat = { bg = c.darker_black },
    NvimInternalError = { fg = c.red }, WinSeparator = { fg = c.line },
    DevIconDefault = { fg = c.red },
    Debug = { fg = b.base08 }, Directory = { fg = b.base0D },
    Error = { fg = b.base00, bg = b.base08 }, ErrorMsg = { fg = b.base08, bg = b.base00 },
    Exception = { fg = b.base08 }, FoldColumn = { bg = "none" },
    Folded = { fg = c.light_grey, bg = c.black2 },
    IncSearch = { fg = b.base01, bg = b.base09 }, CurSearch = { link = "IncSearch" },
    Macro = { fg = b.base08 }, ModeMsg = { fg = b.base0B }, MoreMsg = { fg = b.base0B },
    Question = { fg = b.base0D },
    Search = { fg = b.base01, bg = b.base0A }, Substitute = { fg = b.base01, bg = b.base0A },
    SpecialKey = { fg = b.base03 }, TooLong = { fg = b.base08 },
    Visual = { bg = b.base02 }, VisualNOS = { fg = b.base08 },
    WarningMsg = { fg = b.base08 }, WildMenu = { fg = b.base08, bg = b.base0A },
    Title = { fg = b.base0D }, Conceal = { bg = "NONE" },
    Cursor = { fg = b.base00, bg = b.base05 }, NonText = { fg = b.base03 },
    SignColumn = { fg = b.base03 }, ColorColumn = { bg = c.black2 },
    CursorColumn = { bg = b.base01 }, CursorLine = { bg = c.black2 },
    QuickFixLine = { bg = b.base01 }, healthSuccess = { bg = c.green, fg = c.black },
    WinBar = { bg = "NONE" }, WinBarNC = { bg = "NONE" },

    -- syntax
    Boolean = { fg = b.base09 }, Character = { fg = b.base08 }, Conditional = { fg = b.base0E },
    Constant = { fg = b.base09 }, Define = { fg = b.base0E }, Delimiter = { fg = b.base0F },
    Float = { fg = b.base09 }, Variable = { fg = b.base05 }, Function = { fg = b.base0D },
    Identifier = { fg = b.base08 }, Include = { fg = b.base0D }, Keyword = { fg = b.base0E },
    Label = { fg = b.base0A }, Number = { fg = b.base09 }, Operator = { fg = b.base05 },
    PreProc = { fg = b.base0A }, Repeat = { fg = b.base0A }, Special = { fg = b.base0C },
    SpecialChar = { fg = b.base0F }, Statement = { fg = b.base08 },
    StorageClass = { fg = b.base0A }, String = { fg = b.base0B }, Structure = { fg = b.base0E },
    Tag = { fg = b.base0A }, Todo = { fg = b.base0A, bg = b.base01 },
    Type = { fg = b.base0A }, Typedef = { fg = b.base0A },

    -- treesitter
    ["@variable"] = { fg = b.base05 }, ["@variable.builtin"] = { fg = b.base09 },
    ["@variable.parameter"] = { fg = b.base08 }, ["@variable.member"] = { fg = b.base08 },
    ["@variable.member.key"] = { fg = b.base08 }, ["@module"] = { fg = b.base08 },
    ["@constant"] = { fg = b.base09 }, ["@constant.builtin"] = { fg = b.base09 },
    ["@constant.macro"] = { fg = b.base08 }, ["@string"] = { fg = b.base0B },
    ["@string.regex"] = { fg = b.base0C }, ["@string.escape"] = { fg = b.base0C },
    ["@character"] = { fg = b.base08 }, ["@number"] = { fg = b.base09 },
    ["@number.float"] = { fg = b.base09 }, ["@annotation"] = { fg = b.base0F },
    ["@attribute"] = { fg = b.base0A }, ["@error"] = { fg = b.base08 },
    ["@keyword.exception"] = { fg = b.base08 }, ["@keyword"] = { fg = b.base0E },
    ["@keyword.function"] = { fg = b.base0E }, ["@keyword.return"] = { fg = b.base0E },
    ["@keyword.operator"] = { fg = b.base0E }, ["@keyword.import"] = { link = "Include" },
    ["@keyword.conditional"] = { fg = b.base0E }, ["@keyword.conditional.ternary"] = { fg = b.base0E },
    ["@keyword.repeat"] = { fg = b.base0A }, ["@keyword.storage"] = { fg = b.base0A },
    ["@keyword.directive.define"] = { fg = b.base0E }, ["@keyword.directive"] = { fg = b.base0A },
    ["@function"] = { fg = b.base0D }, ["@function.builtin"] = { fg = b.base0D },
    ["@function.macro"] = { fg = b.base08 }, ["@function.call"] = { fg = b.base0D },
    ["@function.method"] = { fg = b.base0D }, ["@function.method.call"] = { fg = b.base0D },
    ["@constructor"] = { fg = b.base0C }, ["@operator"] = { fg = b.base05 },
    ["@reference"] = { fg = b.base05 },
    ["@punctuation.bracket"] = { fg = b.base07 }, -- radium's polish over base0F
    ["@parenthesis"] = { link = "@punctuation.bracket" },
    ["@punctuation.delimiter"] = { fg = b.base0F }, ["@symbol"] = { fg = b.base0B },
    ["@tag"] = { fg = b.base0A }, ["@tag.attribute"] = { fg = b.base08 },
    ["@tag.delimiter"] = { fg = b.base0F }, ["@text"] = { fg = b.base05 },
    ["@text.emphasis"] = { fg = b.base09 },
    ["@text.strike"] = { fg = b.base0F, strikethrough = true },
    ["@type.builtin"] = { fg = b.base0A }, ["@definition"] = { sp = b.base04, underline = true },
    ["@scope"] = { bold = true }, ["@property"] = { fg = b.base08 },
    ["@markup.heading"] = { fg = b.base0D }, ["@markup.raw"] = { fg = b.base09 },
    ["@markup.link"] = { fg = b.base08 }, ["@markup.link.url"] = { fg = b.base09, underline = true },
    ["@markup.link.label"] = { fg = b.base0C }, ["@markup.list"] = { fg = b.base08 },
    ["@markup.strong"] = { bold = true }, ["@markup.underline"] = { underline = true },
    ["@markup.italic"] = { italic = true }, ["@markup.strikethrough"] = { strikethrough = true },
    ["@markup.quote"] = { bg = c.black2 },
    ["@comment"] = { fg = c.grey_fg }, ["@comment.todo"] = { fg = c.grey, bg = c.white },
    ["@comment.warning"] = { fg = c.black2, bg = b.base09 },
    ["@comment.note"] = { fg = c.black, bg = c.blue },
    ["@comment.danger"] = { fg = c.black2, bg = c.red },
    ["@diff.plus"] = { fg = c.green }, ["@diff.minus"] = { fg = c.red },
    ["@diff.delta"] = { fg = c.light_grey },

    -- lsp / diagnostics
    LspReferenceText = { bg = c.one_bg3 }, LspReferenceRead = { bg = c.one_bg3 },
    LspReferenceWrite = { bg = c.one_bg3 },
    DiagnosticHint = { fg = c.purple }, DiagnosticError = { fg = c.red },
    DiagnosticWarn = { fg = c.yellow }, DiagnosticInfo = { fg = c.green },
    LspSignatureActiveParameter = { fg = c.black, bg = c.green },
    LspInlayHint = { bg = c.black2, fg = c.light_grey },

    -- git / diff
    diffOldFile = { fg = c.baby_pink }, diffNewFile = { fg = c.blue },
    DiffAdd = { bg = mix(c.green, c.black, 90), fg = c.green },
    DiffAdded = { bg = mix(c.green, c.black, 90), fg = c.green },
    DiffChange = { bg = mix(c.light_grey, c.black, 90), fg = c.light_grey },
    DiffChangeDelete = { bg = mix(c.red, c.black, 90), fg = c.red },
    DiffModified = { bg = mix(c.orange, c.black, 90), fg = c.orange },
    DiffDelete = { bg = mix(c.red, c.black, 90), fg = c.red },
    DiffRemoved = { bg = mix(c.red, c.black, 90), fg = c.red },
    DiffText = { fg = c.white, bg = c.black2 },
    gitcommitOverflow = { fg = b.base08 }, gitcommitSummary = { fg = b.base0B },
    gitcommitComment = { fg = b.base03 }, gitcommitUntracked = { fg = b.base03 },
    gitcommitDiscarded = { fg = b.base03 }, gitcommitSelected = { fg = b.base03 },
    gitcommitHeader = { fg = b.base0E }, gitcommitSelectedType = { fg = b.base0D },
    gitcommitUnmergedType = { fg = b.base0D }, gitcommitDiscardedType = { fg = b.base0D },
    gitcommitBranch = { fg = b.base09, bold = true }, gitcommitUntrackedFile = { fg = b.base0A },
    gitcommitUnmergedFile = { fg = b.base08, bold = true },
    gitcommitDiscardedFile = { fg = b.base08, bold = true },
    gitcommitSelectedFile = { fg = b.base0B, bold = true },

    -- telescope (borderless)
    TelescopeNormal = { bg = c.darker_black },
    TelescopePreviewTitle = { fg = c.black, bg = c.green },
    TelescopePromptTitle = { fg = c.black, bg = c.red },
    TelescopeSelection = { bg = c.black2, fg = c.white },
    TelescopeResultsDiffAdd = { fg = c.green }, TelescopeResultsDiffChange = { fg = c.yellow },
    TelescopeResultsDiffDelete = { fg = c.red },
    TelescopeMatching = { bg = c.one_bg, fg = c.blue },
    TelescopeBorder = { fg = c.darker_black, bg = c.darker_black },
    TelescopePromptBorder = { fg = c.black2, bg = c.black2 },
    TelescopePromptNormal = { fg = c.white, bg = c.black2 },
    TelescopeResultsTitle = { fg = c.darker_black, bg = c.darker_black },
    TelescopePromptPrefix = { fg = c.red, bg = c.black2 },

    -- cmp
    CmpItemAbbr = { fg = c.white }, CmpItemAbbrMatch = { fg = c.blue, bold = true },
    CmpDoc = { bg = c.black }, CmpDocBorder = { fg = c.grey_fg }, CmpPmenu = { bg = c.black },
    CmpSel = { link = "PmenuSel", bold = true }, CmpBorder = { fg = c.grey_fg },
    CmpItemKindConstant = { fg = b.base09 }, CmpItemKindFunction = { fg = b.base0D },
    CmpItemKindIdentifier = { fg = b.base08 }, CmpItemKindField = { fg = b.base08 },
    CmpItemKindVariable = { fg = b.base0E }, CmpItemKindSnippet = { fg = c.red },
    CmpItemKindText = { fg = b.base0B }, CmpItemKindStructure = { fg = b.base0E },
    CmpItemKindType = { fg = b.base0A }, CmpItemKindKeyword = { fg = b.base07 },
    CmpItemKindMethod = { fg = b.base0D }, CmpItemKindConstructor = { fg = c.blue },
    CmpItemKindFolder = { fg = b.base07 }, CmpItemKindModule = { fg = b.base0A },
    CmpItemKindProperty = { fg = b.base08 }, CmpItemKindEnum = { fg = c.blue },
    CmpItemKindUnit = { fg = b.base0E }, CmpItemKindClass = { fg = c.teal },
    CmpItemKindFile = { fg = b.base07 }, CmpItemKindInterface = { fg = c.green },
    CmpItemKindColor = { fg = c.white }, CmpItemKindReference = { fg = b.base05 },
    CmpItemKindEnumMember = { fg = c.purple }, CmpItemKindStruct = { fg = b.base0E },
    CmpItemKindValue = { fg = c.cyan }, CmpItemKindEvent = { fg = c.yellow },
    CmpItemKindOperator = { fg = b.base05 }, CmpItemKindTypeParameter = { fg = b.base08 },

    -- nvim-tree
    NvimTreeEmptyFolderName = { fg = c.folder_bg }, NvimTreeEndOfBuffer = { fg = c.darker_black },
    NvimTreeFolderIcon = { fg = c.folder_bg }, NvimTreeFolderName = { fg = c.folder_bg },
    NvimTreeFolderArrowOpen = { fg = c.folder_bg }, NvimTreeFolderArrowClosed = { fg = c.grey_fg },
    NvimTreeGitDirty = { fg = c.red }, NvimTreeIndentMarker = { fg = lighten(c.line, -2) },
    NvimTreeNormal = { bg = c.darker_black }, NvimTreeNormalNC = { bg = c.darker_black },
    NvimTreeOpenedFolderName = { fg = c.folder_bg }, NvimTreeGitIgnored = { fg = c.light_grey },
    NvimTreeWinSeparator = { fg = c.darker_black, bg = c.darker_black },
    NvimTreeWindowPicker = { fg = c.red, bg = c.black2 }, NvimTreeCursorLine = { bg = c.black },
    NvimTreeGitNew = { fg = c.yellow }, NvimTreeGitDeleted = { fg = c.red },
    NvimTreeSpecialFile = { fg = c.yellow, bold = true },
    NvimTreeRootFolder = { fg = c.red, bold = true },

    -- which-key, indent-blankline
    WhichKey = { fg = c.blue }, WhichKeySeparator = { fg = c.light_grey },
    WhichKeyDesc = { fg = c.red }, WhichKeyGroup = { fg = c.green }, WhichKeyValue = { fg = c.green },
    IblChar = { fg = c.line }, IblScopeChar = { fg = c.grey },

    -- statusline
    StatusLine = { bg = stl_bg },
    St_gitIcons = { fg = stl_grey, bg = stl_bg, bold = true },
    St_Lsp = { fg = c.nord_blue, bg = stl_bg }, St_LspMsg = { fg = c.green, bg = stl_bg },
    St_EmptySpace = { fg = c.grey, bg = c.lightbg },
    St_file = { bg = c.lightbg, fg = c.white }, St_file_sep = { bg = stl_bg, fg = c.lightbg },
    St_cwd_icon = { fg = c.one_bg, bg = c.red }, St_cwd_text = { fg = c.white, bg = c.lightbg },
    St_cwd_sep = { fg = c.red, bg = stl_bg },
    St_pos_sep = { fg = c.green, bg = c.lightbg }, St_pos_icon = { fg = c.black, bg = c.green },
    St_pos_text = { fg = c.green, bg = c.lightbg },
    St_lspError = { fg = c.red, bg = stl_bg }, St_lspWarning = { fg = c.yellow, bg = stl_bg },
    St_lspHints = { fg = c.purple, bg = stl_bg }, St_lspInfo = { fg = c.green, bg = stl_bg },

    -- tabufline
    TabLine = { bg = c.black2 }, TabLineFill = { bg = c.black2 }, TbFill = { bg = c.black2 },
    TbBufOn = { fg = c.white, bg = c.black }, TbBufOff = { fg = c.light_grey, bg = c.black2 },
    TbBufOnModified = { fg = c.green, bg = c.black }, TbBufOffModified = { fg = c.red, bg = c.black2 },
    TbBufOnClose = { fg = c.red, bg = c.black }, TbBufOffClose = { fg = c.light_grey, bg = c.black2 },
    TbTabNewBtn = { fg = c.white, bg = c.one_bg2 }, TbTabOn = { fg = c.red, bg = c.black },
    TbTabOff = { fg = c.white, bg = c.black2 }, TbTabTitle = { fg = c.black, bg = c.blue },
    TbCloseAllBufsBtn = { bold = true, bg = c.red, fg = c.black },
  }

  -- scope highlight for indent-blankline's underline styles
  for i = 1, 7 do
    hl["@ibl.scope.underline." .. i] = { bg = c.black2 }
  end

  -- statusline mode blocks
  local modes = {
    Normal = "nord_blue",
    Visual = "cyan",
    Insert = "dark_purple",
    Terminal = "green",
    NTerminal = "yellow",
    Replace = "orange",
    Confirm = "teal",
    Command = "green",
    Select = "blue",
  }
  for mode, col in pairs(modes) do
    hl["St_" .. mode .. "Mode"] = { fg = c.black, bg = c[col], bold = true }
    hl["St_" .. mode .. "ModeSep"] = { fg = c[col], bg = c.grey }
  end

  return hl
end

function M.load()
  if vim.g.colors_name then
    vim.cmd "hi clear"
  end
  vim.o.background = "dark"
  vim.o.termguicolors = true
  vim.g.colors_name = "radium"

  for name, spec in pairs(groups()) do
    vim.api.nvim_set_hl(0, name, spec)
  end

  -- terminal palette
  local c = M.c
  local term = {
    c.black2,
    c.red,
    c.green,
    c.yellow,
    c.blue,
    c.purple,
    c.cyan,
    c.white,
    c.grey,
    c.baby_pink,
    c.vibrant_green,
    c.sun,
    c.nord_blue,
    c.dark_purple,
    c.teal,
    c.white,
  }
  for i, col in ipairs(term) do
    vim.g["terminal_color_" .. (i - 1)] = col
  end
end

return M
