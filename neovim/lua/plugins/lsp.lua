-- LSP configuration using vim.lsp.config API (Neovim 0.11+)
local cmp_caps = require('cmp_nvim_lsp').default_capabilities()

-- Always enable diagnostic navigation
vim.keymap.set('n', ']g', vim.diagnostic.goto_next)
vim.keymap.set('n', '[g', vim.diagnostic.goto_prev)

-- Only enable these keymaps when there's an active lsp attached
local on_attach = function(client, bufnr)
  local opts = { noremap=true, silent=true }
  local buf_map = vim.api.nvim_buf_set_keymap
  buf_map(bufnr, 'n', 'gd', '<cmd>lua vim.lsp.buf.definition()<CR>', opts)
  buf_map(bufnr, 'n', 'K',  '<cmd>lua vim.lsp.buf.hover()<CR>', opts)
  buf_map(bufnr, 'n', '<leader>q', '<cmd>lua vim.diagnostic.setloclist()<CR>', opts)
end

-- When you stop moving the cursor for some milliseconds (4000ms) pops up diagnostic window
vim.api.nvim_create_autocmd("CursorHold", {
  callback = function()
    vim.diagnostic.open_float(nil, { focus = false })
  end
})

-------------------------------------------------------- C/C++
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

-------------------------------------------------------- Rust
vim.lsp.config('rust_analyzer', {
  settings = { ['rust-analyzer'] = {} },
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-------------------------------------------------------- Python
vim.lsp.config('pyright', {
  capabilities = cmp_caps,
  on_attach = on_attach,
})

-------------------------------------------------------- Web Dev
vim.lsp.config('jsonls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('cssls', { capabilities = cmp_caps, on_attach = on_attach })
vim.lsp.config('html', { capabilities = cmp_caps, on_attach = on_attach })

-------------------------------------------------------- Regal
vim.lsp.config('regal', { 
  cmd = {
    "/Users/theo.lincke/Development/builds/regal/regal",
    "language-server"
  }
})

-------------------------------------------------------- Vue Language Server
vim.lsp.config('vue_ls', {
  cmd = { "/Users/theo.lincke/.nvm/versions/node/v26.7.0/bin/vue-language-server", "--stdio" }
})

-------------------------------------------------------- Yaml LS
vim.lsp.config('yamlls', {
  settings = {
    yaml = {
      schemas = {
        kubernetes = {
          "k8s/*.yaml",
          "kubernetes/*.yaml",
          "deployment.yaml",
          "service.yaml",
          "pod.yaml",
        },
      },
      validate = true,
      schemaStore = {
        enable = true,
        -- omit `url` to use the default SchemaStore catalog
      },
    },
  },
})

-------------------------------------------------------- All of them
vim.lsp.enable({
  'neocmake',
  'pyright',
  'gopls',
  'regal',
  'clangd',
  'rust_analyzer',
  'jsonls',
  'ts_ls',
  'tailwindcss',
  'eslint',
  'html',
  'cssls',
  'terraformls',
  'vue_ls',
  'yamlls',
})
