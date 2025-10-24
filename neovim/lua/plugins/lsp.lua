-- LSP configuration using vim.lsp.config API (Neovim 0.11+)
local cmp_caps = require('cmp_nvim_lsp').default_capabilities()

-- Shared on_attach for all servers
local on_attach = function(client, bufnr)
  local opts = { noremap=true, silent=true }
  local buf_map = vim.api.nvim_buf_set_keymap
  
  -- LSP keymaps
  buf_map(bufnr, 'n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', opts)
  buf_map(bufnr, 'n', 'K',  '<cmd>lua vim.lsp.buf.hover()<CR>', opts)
  buf_map(bufnr, 'n', '[d', '<cmd>lua vim.diagnostic.goto_prev()<CR>', opts)
  buf_map(bufnr, 'n', ']d', '<cmd>lua vim.diagnostic.goto_next()<CR>', opts)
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

-- Rust
vim.lsp.config('rust_analyzer', {
  settings = { ['rust-analyzer'] = {} },
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-- Python
vim.lsp.config('pyright', {
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-- Go
vim.lsp.config('gopls', {
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-- JavaScript / TypeScript
vim.lsp.config('ts_ls', {})

-- Deno
vim.lsp.config('denols', {
  capabilities = cmp_caps,
  on_attach = on_attach,
  root_markers = { "deno.json", "deno.jsonc" },
})

-- JSON / CSS / HTML
vim.lsp.config('jsonls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('cssls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('html', { capabilities = cmp_caps, on_attach = on_attach })

-- Lean / Zig
vim.lsp.config('leanls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('zls', { capabilities = cmp_caps, on_attach = on_attach })

-- Enable all configured servers
vim.lsp.enable({
  'clangd',
  'rust_analyzer',
  'pyright',
  'gopls',
  'ts_ls',
  'denols',
  'jsonls',
  'cssls',
  'html',
  'leanls',
  'zls',
})
