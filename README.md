# nvim-flake

My Neovim config, packaged by Nix. Every plugin, grammar and daily language
server is pinned by `flake.lock`, so nothing is downloaded when Neovim starts.

```sh
nix run github:tsorak/nvim-flake            # try it anywhere
nix run github:tsorak/nvim-flake -- file.rs
```

It started life as an NvChad config. NvChad is gone, but its look and
behaviour are kept: the radium theme, statusline, buffer tabline, terminals,
keymaps, completion menu and LSP defaults are all reimplemented in `config/`.

## Layout

```
flake.nix               packages.default, apps.default, overlays.default
nix/package.nix         wraps Neovim: plugins, tools on PATH, config
nix/lsp-servers.nix     language server registry (see below)
config/init.lua         entry point
config/colors/          radium colorscheme
config/lua/nvimflake/
  options.lua           editor options
  mappings.lua          keymaps (NvChad defaults + my own)
  plugins.lua           plugin setup
  completion.lua        nvim-cmp, LuaSnip, autopairs (loaded on InsertEnter)
  lsp/init.lua          LSP keymaps, diagnostics, per-server settings
  lsp/auto.lua          automatic server installation
  statusline.lua, tabufline.lua, term.lua, theme.lua
```

## Language servers

Open a file and its language server starts, with no per-project setup:

1. If the server's binary is on `PATH` (a project dev shell, direnv), that
   one is used.
2. The servers marked `bundled = true` in `nix/lsp-servers.nix` ship with the
   package: nixd, lua_ls, rust_analyzer, zls, clangd, denols, taplo. These
   come after anything else on PATH.
3. Any other server in the registry is built with `nix build` from this
   flake's pinned nixpkgs, in the background, when the first matching file
   opens and the server would actually attach there (root markers etc.). It
   is GC-rooted in `~/.local/state/nvim/nvim-flake/lsp/`, so later starts
   are instant and offline.

`:LspAuto` shows every server's state. To add a language, add one line to
`nix/lsp-servers.nix` with the nvim-lspconfig server name, the nixpkgs
attribute, and its binary.

## Updating

```sh
nix flake update   # newer nixpkgs: plugins, Neovim, servers
```

Servers installed on demand are rebuilt automatically for the new nixpkgs
revision, and old GC roots are removed.

On NixOS, the overlay provides `pkgs.nvim-flake`, built from this flake's own
lock:

```nix
inputs.nvim-flake.url = "github:tsorak/nvim-flake";
# ...
nixpkgs.overlays = [ nvim-flake.overlays.default ];
environment.systemPackages = [ pkgs.nvim-flake ];
```
