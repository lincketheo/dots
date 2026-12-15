-- LSP configuration using vim.lsp.config API (Neovim 0.11+)
local cmp_caps = require('cmp_nvim_lsp').default_capabilities()

-- Shared on_attach for all servers
local on_attach = function(client, bufnr)
  local opts = { noremap=true, silent=true }
  local buf_map = vim.api.nvim_buf_set_keymap
  
  -- LSP keymaps
  buf_map(bufnr, 'n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', opts)
  buf_map(bufnr, 'n', 'K',  '<cmd>lua vim.lsp.buf.hover()<CR>', opts)
  buf_map(bufnr, 'n', '[d', '<cmd>lua vim.diagnostic.jump({ count = -1 })<CR>', opts)
  buf_map(bufnr, 'n', ']d', '<cmd>lua vim.diagnostic.jump({ count = 1 })<CR>', opts)
  buf_map(bufnr, 'n', '<leader>q', '<cmd>lua vim.diagnostic.setloclist()<CR>', opts)
end

-- Auto-popup diagnostics on cursor hold
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end
})

-- C/C++
vim.lsp.config('clangd', {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--suggest-missing-includes",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "h", "hpp" },
  root_markers = { "compile_commands.json", ".git" },
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-- Zig
vim.lsp.config('zls', {
  cmd = { 'zls' },
  filetypes = { 'zig', 'zon' },
  root_markers = { 'build.zig', 'build.zig.zon', '.git' },
  capabilities = cmp_caps,
  on_attach = on_attach,
  settings = {
    zls = {
      enable_build_on_save = true,
      semantic_tokens = 'full',
    },
  },
})

-- Python
vim.lsp.config('pyright', {
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-- Rust

vim.lsp.config('rust_analyzer', {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_markers = { 'Cargo.toml', '.git' },
  capabilities = cmp_caps,
  on_attach = on_attach,
  settings = {
    ['rust-analyzer'] = {
      -- No linkedProjects: let rust-analyzer discover Cargo.toml from root_markers.
      -- Setting it to a non-existent rust-project.json makes it refuse to load
      -- the workspace entirely. Only set it for non-Cargo projects.
      checkOnSave = true,
      cargo = {
        features = "all",
        -- Required for crates whose code comes from build.rs (e.g. OUT_DIR
        -- codegen like tonic::include_proto!).
        buildScripts = {
          enable = true,
        },
      },
    }
  },
})

-- JSON / CSS / HTML
vim.lsp.config('jsonls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('cssls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('html', { capabilities = cmp_caps, on_attach = on_attach })


-- Enable all configured servers
vim.lsp.enable({
  'clangd',
  'pyright',
  'jsonls',
  'cssls',
  'html',
  'neocmake',
  'zls',
  'rust_analyzer',
})
