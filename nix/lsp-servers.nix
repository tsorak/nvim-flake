# Language servers, keyed by their nvim-lspconfig name.
#
#   pkg      nixpkgs attribute path providing the server
#   bin      executable the server is started with (used to find it on PATH)
#   bundled  ship it inside the package (works offline); everything else is
#            fetched with `nix build` the first time a matching file is opened
#
# Filetypes and root markers come from nvim-lspconfig, so adding a language
# is just one line here. A server already on PATH (e.g. from a project's dev
# shell) always takes precedence over both.
{
  # daily drivers: bundled
  clangd = {
    pkg = "clang-tools";
    bin = "clangd";
    bundled = true;
  };
  denols = {
    pkg = "deno";
    bin = "deno";
    bundled = true;
  };
  lua_ls = {
    pkg = "lua-language-server";
    bin = "lua-language-server";
    bundled = true;
  };
  nixd = {
    pkg = "nixd";
    bin = "nixd";
    bundled = true;
  };
  rust_analyzer = {
    pkg = "rust-analyzer";
    bin = "rust-analyzer";
    bundled = true;
  };
  taplo = {
    pkg = "taplo";
    bin = "taplo";
    bundled = true;
  };
  zls = {
    pkg = "zls";
    bin = "zls";
    bundled = true;
  };

  # on demand
  basedpyright = {
    pkg = "basedpyright";
    bin = "basedpyright-langserver";
  };
  bashls = {
    pkg = "bash-language-server";
    bin = "bash-language-server";
  };
  buf_ls = {
    pkg = "buf";
    bin = "buf";
  };
  clojure_lsp = {
    pkg = "clojure-lsp";
    bin = "clojure-lsp";
  };
  csharp_ls = {
    pkg = "csharp-ls";
    bin = "csharp-ls";
  };
  cssls = {
    pkg = "vscode-langservers-extracted";
    bin = "vscode-css-language-server";
  };
  docker_compose_language_service = {
    pkg = "docker-compose-language-service";
    bin = "docker-compose-langserver";
  };
  dockerls = {
    pkg = "dockerfile-language-server";
    bin = "docker-langserver";
  };
  elixirls = {
    pkg = "elixir-ls";
    bin = "elixir-ls";
  };
  elp = {
    pkg = "erlang-language-platform";
    bin = "elp";
  };
  fish_lsp = {
    pkg = "fish-lsp";
    bin = "fish-lsp";
  };
  gleam = {
    pkg = "gleam";
    bin = "gleam";
  };
  glsl_analyzer = {
    pkg = "glsl_analyzer";
    bin = "glsl_analyzer";
  };
  gopls = {
    pkg = "gopls";
    bin = "gopls";
  };
  hls = {
    pkg = "haskell-language-server";
    bin = "haskell-language-server-wrapper";
  };
  html = {
    pkg = "vscode-langservers-extracted";
    bin = "vscode-html-language-server";
  };
  jdtls = {
    pkg = "jdt-language-server";
    bin = "jdtls";
  };
  jsonls = {
    pkg = "vscode-langservers-extracted";
    bin = "vscode-json-language-server";
  };
  just = {
    pkg = "just-lsp";
    bin = "just-lsp";
  };
  kotlin_language_server = {
    pkg = "kotlin-language-server";
    bin = "kotlin-language-server";
  };
  marksman = {
    pkg = "marksman";
    bin = "marksman";
  };
  metals = {
    pkg = "metals";
    bin = "metals";
  };
  neocmake = {
    pkg = "neocmakelsp";
    bin = "neocmakelsp";
  };
  nim_langserver = {
    pkg = "nimlangserver";
    bin = "nimlangserver";
  };
  nushell = {
    pkg = "nushell";
    bin = "nu";
  };
  ocamllsp = {
    pkg = "ocamlPackages.ocaml-lsp";
    bin = "ocamllsp";
  };
  ols = {
    pkg = "ols";
    bin = "ols";
  };
  phpactor = {
    pkg = "phpactor";
    bin = "phpactor";
  };
  ruby_lsp = {
    pkg = "ruby-lsp";
    bin = "ruby-lsp";
  };
  ruff = {
    pkg = "ruff";
    bin = "ruff";
  };
  starpls = {
    pkg = "starpls";
    bin = "starpls";
  };
  svelte = {
    pkg = "svelte-language-server";
    bin = "svelteserver";
  };
  tailwindcss = {
    pkg = "tailwindcss-language-server";
    bin = "tailwindcss-language-server";
  };
  terraformls = {
    pkg = "terraform-ls";
    bin = "terraform-ls";
  };
  texlab = {
    pkg = "texlab";
    bin = "texlab";
  };
  tinymist = {
    pkg = "tinymist";
    bin = "tinymist";
  };
  ts_ls = {
    pkg = "typescript-language-server";
    bin = "typescript-language-server";
  };
  yamlls = {
    pkg = "yaml-language-server";
    bin = "yaml-language-server";
  };
}
