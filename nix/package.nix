{
  lib,
  pkgs,
  neovim-unwrapped,
  wrapNeovimUnstable,
  vimPlugins,
  # the flake's nixpkgs input, used to fetch language servers on demand
  nixpkgs,
}:
let
  servers = import ./lsp-servers.nix;

  getPkg = attr: lib.getAttrFromPath (lib.splitString "." attr) pkgs;

  plugins = with vimPlugins; [
    # ui
    nvim-web-devicons
    indent-blankline-nvim
    which-key-nvim
    nvim-tree-lua
    plenary-nvim
    telescope-nvim

    # editing
    nvim-treesitter.withAllGrammars
    nvim-autopairs
    nvim-surround
    vim-visual-multi
    vim-sleuth
    moveline-nvim
    crates-nvim

    # completion / snippets
    nvim-cmp
    cmp-nvim-lsp
    cmp-nvim-lua
    cmp-buffer
    cmp-path
    cmp_luasnip
    luasnip
    friendly-snippets

    # lsp, formatting, git
    nvim-lspconfig
    conform-nvim
    gitsigns-nvim
  ];

  # Tools put at the END of PATH: anything from a project shell wins.
  tools =
    lib.unique (map (s: getPkg s.pkg) (lib.filter (s: s.bundled or false) (lib.attrValues servers)))
    ++ (with pkgs; [
      stylua # conform
      ripgrep # telescope live_grep
      fd # telescope find_files
    ]);

  # Handed to the Lua config as vim.g.nvimflake. The nixpkgs path is passed
  # without string context so the source is not dragged into the closure;
  # at runtime it is used if present, otherwise the pinned GitHub revision.
  meta = {
    servers = lib.mapAttrs (_: s: {
      inherit (s) pkg bin;
      bundled = s.bundled or false;
    }) servers;
    nixpkgs = {
      path = builtins.unsafeDiscardStringContext nixpkgs.outPath;
      rev = nixpkgs.rev or null;
      narHash = nixpkgs.narHash or null;
    };
  };

  config = lib.fileset.toSource {
    root = ../config;
    fileset = ../config;
  };

in
wrapNeovimUnstable neovim-unwrapped {
  inherit plugins;
  withPython3 = false;
  withNodeJs = false;
  withRuby = false;
  luaRcContent = ''
    vim.g.nvimflake = ${lib.generators.toLua { } meta}
    vim.opt.rtp:prepend("${config}")
    dofile("${config}/init.lua")
  '';
  wrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath tools)
  ];
}
