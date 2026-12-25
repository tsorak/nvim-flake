-- LSP: shared client settings, keymaps, diagnostics and per-server tweaks.
-- Which servers run, and where their binaries come from, is handled by
-- nvimflake.lsp.auto.

local map = vim.keymap.set
local sev = vim.diagnostic.severity

vim.diagnostic.config {
  virtual_text = { prefix = "\u{f445}" },
  signs = {
    text = { [sev.ERROR] = "\u{f0159}", [sev.WARN] = "\u{f071}", [sev.INFO] = "\u{f02fc}", [sev.HINT] = "\u{f0335}" },
  },
  underline = true,
  float = { border = "single" },
}

------------------------------------------------------------ all servers --

vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
  -- use treesitter highlighting, not semantic tokens
  on_init = function(client)
    if client:supports_method "textDocument/semanticTokens" then
      client.server_capabilities.semanticTokensProvider = nil
    end
  end,
})

-- Signature help pops up while typing a trigger character, e.g. "(" or ","
local function signature_on_type(client, bufnr)
  local provider = client.server_capabilities.signatureHelpProvider
  local triggers = provider and provider.triggerCharacters
  if not triggers then
    return
  end
  local group = vim.api.nvim_create_augroup("NvimflakeSignature", { clear = false })
  vim.api.nvim_clear_autocmds { group = group, buffer = bufnr }
  vim.api.nvim_create_autocmd("TextChangedI", {
    group = group,
    buffer = bufnr,
    callback = function()
      local line = vim.api.nvim_get_current_line()
      local col = vim.api.nvim_win_get_cursor(0)[2]
      local cur, prev = line:sub(col, col), line:sub(col - 1, col - 1)
      if vim.tbl_contains(triggers, cur) or vim.tbl_contains(triggers, prev) then
        vim.lsp.buf.signature_help { focus = false, silent = true, max_height = 7, border = "single" }
      end
    end,
  })
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("NvimflakeLspAttach", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local function opts(desc)
      return { buffer = bufnr, desc = "LSP " .. desc }
    end

    map("n", "gD", vim.lsp.buf.declaration, opts "Go to declaration")
    map("n", "gd", vim.lsp.buf.definition, opts "Go to definition")
    map("n", "gi", vim.lsp.buf.implementation, opts "Go to implementation")
    map("n", "<leader>sh", vim.lsp.buf.signature_help, opts "Show signature help")
    map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts "Add workspace folder")
    map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts "Remove workspace folder")
    map("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts "List workspace folders")
    map("n", "<leader>D", vim.lsp.buf.type_definition, opts "Go to type definition")
    map("n", "<leader>ra", vim.lsp.buf.rename, opts "Rename")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts "Code action")
    -- (gr is mapped globally to Telescope lsp_references in mappings.lua)

    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client then
      vim.schedule(function()
        signature_on_type(client, bufnr)
      end)
    end
  end,
})

---------------------------------------------------------- per server --

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      workspace = {
        library = {
          vim.fn.expand "$VIMRUNTIME/lua",
          vim.fn.expand "$VIMRUNTIME/lua/vim/lsp",
          "${3rd}/luv/library",
        },
        maxPreload = 100000,
        preloadFileSize = 10000,
      },
    },
  },
})

-- NixOS / home-manager option completion, when my system flake is present.
local flake = vim.fn.expand "~/nixos"
if vim.uv.fs_stat(flake .. "/flake.nix") then
  local host = vim.fn.hostname()
  vim.lsp.config("nixd", {
    settings = {
      nixd = {
        nixpkgs = {
          expr = string.format('import (builtins.getFlake "%s").inputs.nixpkgs { }', flake),
        },
        options = {
          nixos = {
            expr = string.format('(builtins.getFlake "%s").nixosConfigurations.%s.options', flake, host),
          },
          ["home-manager"] = {
            expr = string.format(
              '(builtins.getFlake "%s").nixosConfigurations.%s.options.home-manager.users.type.getSubOptions []',
              flake,
              host
            ),
          },
        },
      },
    },
  })
end

vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
      procMacro = {
        ignored = {
          leptos_macro = { "component", "server" },
        },
      },
    },
  },
})

-- Only in actual Tailwind projects. lspconfig falls back to any .git root,
-- which would start (and auto-install) it for every HTML/JS/TS file.
vim.lsp.config("tailwindcss", {
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local markers = require("lspconfig.util").insert_package_json(
      { "tailwind.config.js", "tailwind.config.cjs", "tailwind.config.mjs", "tailwind.config.ts" },
      "tailwindcss",
      fname
    )
    local found = vim.fs.find(markers, { path = fname, upward = true })[1]
    if found then
      on_dir(vim.fs.dirname(found))
    end
  end,
})

-- lspconfig ships no default cmd for elixir-ls
vim.lsp.config("elixirls", { cmd = { "elixir-ls" } })

require("nvimflake.lsp.auto").setup()
