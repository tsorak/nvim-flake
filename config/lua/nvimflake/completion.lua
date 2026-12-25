-- Completion, snippets and autopairs. Loaded on the first InsertEnter.

local luasnip = require "luasnip"
luasnip.config.set_config { history = true, updateevents = "TextChanged,TextChangedI" }
require("luasnip.loaders.from_vscode").lazy_load() -- friendly-snippets

-- leave snippet mode when leaving insert mode outside a jump
vim.api.nvim_create_autocmd("InsertLeave", {
  callback = function()
    if luasnip.session.current_nodes[vim.api.nvim_get_current_buf()] and not luasnip.session.jump_active then
      luasnip.unlink_current()
    end
  end,
})

require("nvim-autopairs").setup {
  fast_wrap = {},
  disable_filetype = { "TelescopePrompt", "vim" },
}

-- stylua: ignore
local kind_icons = {
  Namespace = "\u{f0317}", Text = "\u{f027f}", Method = "\u{f01a7}", Function = "\u{f01a7}",
  Constructor = "\u{f423}", Field = "\u{f0722}", Variable = "\u{f002b}", Class = "\u{f0831}",
  Interface = "\u{f0e8}", Module = "\u{f487}", Property = "\u{f0722}", Unit = "\u{f046d}",
  Value = "\u{f03a0}", Enum = "\u{f15d}", Keyword = "\u{f030b}", Snippet = "\u{f44f}",
  Color = "\u{f14fb}", File = "\u{f021a}", Reference = "\u{f0207}", Folder = "\u{f024b}",
  EnumMember = "\u{f15d}", Constant = "\u{f03ff}", Struct = "\u{f0645}", Event = "\u{f0e7}",
  Operator = "\u{f0195}", TypeParameter = "\u{f0284}", Table = "\u{f0ce}", Object = "\u{f0169}",
  Tag = "\u{f02b}", Boolean = "\u{f042}", Number = "\u{f292}", Null = "\u{f07e2}",
  String = "\u{f027f}", Calendar = "\u{f073}", Watch = "\u{f0954}", Package = "\u{e624}",
}

local cmp = require "cmp"

cmp.setup {
  completion = { completeopt = "menu,menuone" },

  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },

  formatting = {
    fields = { "abbr", "kind", "menu" },
    format = function(_, item)
      local kind = item.kind or ""
      item.kind = " " .. (kind_icons[kind] or "") .. " " .. kind
      item.menu_hl_group = "comment"
      if #item.abbr > 60 then
        item.abbr = item.abbr:sub(1, 60) .. "…"
      end
      return item
    end,
  },

  window = {
    completion = {
      scrollbar = false,
      side_padding = 1,
      winhighlight = "Normal:CmpPmenu,CursorLine:CmpSel,Search:None,FloatBorder:CmpBorder",
      border = "single",
    },
    documentation = {
      border = "single",
      winhighlight = "Normal:CmpDoc,FloatBorder:CmpDocBorder",
    },
  },

  mapping = {
    ["<C-p>"] = cmp.mapping.select_prev_item(),
    ["<C-n>"] = cmp.mapping.select_next_item(),
    ["<C-d>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-e>"] = cmp.mapping.close(),
    ["<CR>"] = cmp.mapping.confirm { behavior = cmp.ConfirmBehavior.Insert, select = true },

    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      else
        fallback()
      end
    end, { "i", "s" }),

    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
  },

  sources = {
    { name = "nvim_lsp" },
    { name = "luasnip" },
    { name = "buffer" },
    { name = "nvim_lua" },
    { name = "path" },
  },
}

cmp.event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
