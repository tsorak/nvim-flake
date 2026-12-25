-- Entry point, loaded by the Nix wrapper (see nix/package.nix).
-- Plugins are installed by Nix; nothing is downloaded at runtime.

-- Byte-compile and cache Lua modules (what lazy.nvim used to do for us)
vim.loader.enable()

-- Keep this config hermetic: ignore ~/.config/nvim and system config dirs.
for _, dir in ipairs { vim.fn.stdpath "config", vim.fn.stdpath "config" .. "/after" } do
  vim.opt.rtp:remove(dir)
end

vim.g.mapleader = " "

-- Unused builtin plugins
for _, plugin in ipairs {
  "2html_plugin",
  "tohtml",
  "getscript",
  "getscriptPlugin",
  "gzip",
  "logipat",
  "netrw",
  "netrwPlugin",
  "netrwSettings",
  "netrwFileHandlers",
  "matchit",
  "tar",
  "tarPlugin",
  "rrhelper",
  "spellfile_plugin",
  "vimball",
  "vimballPlugin",
  "zip",
  "zipPlugin",
  "tutor_mode_plugin",
  "rplugin",
} do
  vim.g["loaded_" .. plugin] = 1
end

require "nvimflake.options"
vim.cmd.colorscheme "radium"
require "nvimflake.autocmds"
require "nvimflake.plugins"
require "nvimflake.lsp"
require "nvimflake.mappings"
