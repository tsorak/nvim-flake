-- Plugin setup. Every plugin is installed by Nix (see nix/package.nix) and
-- already on the runtimepath; this file only configures them.

-------------------------------------------------------------------- ui --

require("nvim-web-devicons").setup {}

require("nvimflake.statusline").setup()
require("nvimflake.tabufline").setup()

local ibl_hooks = require "ibl.hooks"
ibl_hooks.register(ibl_hooks.type.WHITESPACE, ibl_hooks.builtin.hide_first_space_indent_level)
require("ibl").setup {
  indent = { char = "\u{2502}", highlight = "IblChar" },
  scope = { char = "\u{2502}", highlight = "IblScopeChar" },
}

require("which-key").setup {}

------------------------------------------------------------- file tree --

require("nvim-tree").setup {
  filters = { dotfiles = false },
  disable_netrw = true,
  hijack_cursor = true,
  sync_root_with_cwd = true,
  update_focused_file = { enable = true, update_root = false },
  view = { width = 30, preserve_window_proportions = true },
  renderer = {
    root_folder_label = false,
    highlight_git = true,
    indent_markers = { enable = true },
    icons = {
      glyphs = {
        default = "\u{f021a}",
        folder = {
          default = "\u{e6ad}",
          empty = "\u{ea83}",
          empty_open = "\u{ebdf}",
          open = "\u{eaf6}",
          symlink = "\u{eaed}",
        },
        git = { unmerged = "\u{eafe}" },
      },
    },
  },
}

------------------------------------------------------------- telescope --

require("telescope").setup {
  defaults = {
    prompt_prefix = " \u{f002}  ",
    selection_caret = " ",
    entry_prefix = " ",
    sorting_strategy = "ascending",
    layout_config = {
      horizontal = { prompt_position = "top", preview_width = 0.55 },
      width = 0.87,
      height = 0.80,
    },
    mappings = {
      n = { ["q"] = "close" },
    },
  },
}

------------------------------------------------------------------- git --

require("gitsigns").setup {
  signs = {
    delete = { text = "\u{f0375}" },
    changedelete = { text = "\u{f1556}" },
  },
}

------------------------------------------------------------ formatting --

require("conform").setup {
  formatters_by_ft = {
    lua = { "stylua" },
    -- css = { "prettier" },
    -- html = { "prettier" },
  },
}

------------------------------------------------------------- deferred --

vim.api.nvim_create_autocmd("InsertEnter", {
  once = true,
  callback = function()
    require "nvimflake.completion"
  end,
})

------------------------------------------------------------------ misc --

require("nvim-surround").setup {}

-- crates.nvim: Cargo.toml versions/features. Its in-process language server
-- feeds completion, hover and code actions through the normal LSP paths.
vim.api.nvim_create_autocmd("BufRead", {
  pattern = "Cargo.toml",
  once = true,
  callback = function()
    require("crates").setup {
      lsp = { enabled = true, actions = true, completion = true, hover = true },
    }
  end,
})
