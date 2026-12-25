-- Automatic language servers.
--
-- The server registry (nix/lsp-servers.nix) is passed in as vim.g.nvimflake.
-- For every server:
--   1. If its binary is already on PATH, it is used. A project dev shell or
--      direnv therefore always wins; the servers bundled with this package
--      sit at the END of PATH as a fallback.
--   2. Otherwise, when a buffer of one of its filetypes opens (and the server
--      would actually attach there: root markers etc.), the server is built
--      with `nix build` from this flake's pinned nixpkgs, in the background.
--      The result is GC-rooted under stdpath("state")/nvim-flake/lsp, so it
--      survives garbage collection and starts instantly next time.
--
-- :LspAuto shows the state of every server.

local M = {}

local meta = vim.g.nvimflake or { servers = {}, nixpkgs = {} }
local servers = meta.servers or {}
local root = vim.fn.stdpath "state" .. "/nvim-flake/lsp"

local state = {} -- name -> "enabled" | "installing" | "failed" | "unavailable"
local ft_index -- filetype -> { server names }, built lazily

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "nvim-flake" })
end

-- Identifies the nixpkgs revision, so a flake update rebuilds the servers.
local function rev_tag()
  return (meta.nixpkgs.rev or meta.nixpkgs.narHash or "unpinned"):gsub("[^%w]", ""):sub(1, 12)
end

local function flake_ref()
  local np = meta.nixpkgs
  if np.path and vim.uv.fs_stat(np.path) then
    return "path:" .. np.path
  elseif np.rev then
    return "github:NixOS/nixpkgs/" .. np.rev
  end
  return "nixpkgs"
end

local function link_base(name)
  return root .. "/" .. name .. "-" .. rev_tag()
end

-- Append a directory to PATH (appended, so project tools keep priority).
local function add_path(dir)
  local parts = vim.split(vim.env.PATH or "", ":", { plain = true })
  if not vim.tbl_contains(parts, dir) then
    vim.env.PATH = (vim.env.PATH or "") .. ":" .. dir
  end
end

-- Find `bin` inside a list of store paths; put its directory on PATH.
local function activate(paths, bin)
  for _, p in ipairs(paths) do
    local dir = vim.fs.joinpath(p, "bin")
    if vim.fn.executable(vim.fs.joinpath(dir, bin)) == 1 then
      add_path(dir)
      return true
    end
  end
  return false
end

-- A server built earlier for this nixpkgs revision?
local function from_cache(name, spec)
  local links = vim.fn.glob(link_base(name) .. "*", false, true)
  local paths = vim.tbl_map(function(l)
    return vim.uv.fs_realpath(l) or l
  end, links)
  return activate(paths, spec.bin)
end

local function enable(name)
  state[name] = "enabled"
  vim.lsp.enable(name)
end

-- After an async install: attach to the buffers that are already open.
-- (vim.lsp.enable does this itself only once startup is complete.)
local function enable_late(name)
  enable(name)
  if vim.v.vim_did_enter == 1 then
    return
  end
  local fts = (vim.lsp.config[name] or {}).filetypes or {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(fts, vim.bo[buf].filetype) then
      vim.api.nvim_exec_autocmds("FileType", { group = "nvim.lsp.enable", buffer = buf, modeline = false })
    end
  end
end

local function install(name, spec)
  if vim.fn.executable "nix" ~= 1 then
    state[name] = "unavailable"
    notify(("%s is not installed and `nix` is not on PATH to fetch it"):format(name), vim.log.levels.WARN)
    return
  end

  state[name] = "installing"
  vim.fn.mkdir(root, "p")

  -- drop GC roots from older nixpkgs revisions of this server
  for _, old in ipairs(vim.fn.glob(root .. "/" .. name .. "-*", false, true)) do
    if not vim.startswith(old, link_base(name)) then
      os.remove(old)
    end
  end

  notify(("Installing %s (%s) with nix…"):format(name, spec.pkg))
  local cmd = {
    "nix",
    "--extra-experimental-features",
    "nix-command flakes",
    "build",
    "--print-out-paths",
    "--out-link",
    link_base(name),
    flake_ref() .. "#" .. spec.pkg,
  }
  vim.system(
    cmd,
    { text = true },
    vim.schedule_wrap(function(res)
      if res.code ~= 0 then
        state[name] = "failed"
        local err = vim.trim(res.stderr or ""):match "[^\n]*$" or ""
        notify(("Installing %s failed: %s"):format(name, err), vim.log.levels.ERROR)
        return
      end
      if activate(vim.split(vim.trim(res.stdout), "\n"), spec.bin) then
        notify(("%s installed"):format(name))
        enable_late(name)
      else
        state[name] = "failed"
        notify(("%s built, but no `%s` binary in it"):format(name, spec.bin), vim.log.levels.ERROR)
      end
    end)
  )
end

-- Would `name` attach to `bufnr`? Calls `cb` if so. Avoids installing e.g.
-- tailwindcss for every CSS file, or ts_ls inside a Deno project.
local function if_attaches(name, bufnr, cb)
  local cfg = vim.lsp.config[name]
  if not cfg then
    return
  end
  if type(cfg.root_dir) == "function" then
    local done = false
    pcall(cfg.root_dir, bufnr, function(dir)
      if dir and not done then
        done = true
        cb()
      end
    end)
  elseif cfg.workspace_required and cfg.root_markers then
    if vim.fs.root(bufnr, cfg.root_markers) then
      cb()
    end
  else
    cb()
  end
end

local function build_ft_index()
  ft_index = {}
  for name in pairs(servers) do
    if not state[name] then
      local cfg = vim.lsp.config[name]
      for _, ft in ipairs(cfg and cfg.filetypes or {}) do
        ft_index[ft] = ft_index[ft] or {}
        table.insert(ft_index[ft], name)
      end
    end
  end
end

local function on_filetype(args)
  if vim.bo[args.buf].buftype ~= "" then
    return -- previews, help, scratch buffers
  end
  if not ft_index then
    build_ft_index()
  end
  for _, name in ipairs(ft_index[args.match] or {}) do
    if not state[name] then
      local spec = servers[name]
      if vim.fn.executable(spec.bin) == 1 or from_cache(name, spec) then
        enable(name)
      else
        if_attaches(name, args.buf, function()
          install(name, spec)
        end)
      end
    end
  end
end

function M.setup()
  -- Everything already available (PATH, bundled, or built before) is enabled
  -- right away; vim.lsp.enable only starts a server for matching buffers.
  local ready = {}
  for name, spec in pairs(servers) do
    if vim.fn.executable(spec.bin) == 1 or from_cache(name, spec) then
      state[name] = "enabled"
      table.insert(ready, name)
    end
  end
  vim.lsp.enable(ready)

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("NvimflakeLspAuto", { clear = true }),
    callback = on_filetype,
  })

  vim.api.nvim_create_user_command("LspAuto", function()
    local lines = {}
    local names = vim.tbl_keys(servers)
    table.sort(names)
    for _, name in ipairs(names) do
      local spec = servers[name]
      local where = vim.fn.exepath(spec.bin)
      table.insert(lines, ("%-34s %-12s %s"):format(name, state[name] or "idle", where ~= "" and where or spec.pkg))
    end
    vim.api.nvim_echo({ { table.concat(lines, "\n") } }, false, {})
  end, { desc = "Show automatic LSP server status" })
end

return M
