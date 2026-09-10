-- Auto-format on save via LSP

vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = { '*.c', '*.cpp', '*.h', '*.hpp', '*.objc', '*.objcpp', '*.java' },
  callback = function()
    vim.lsp.buf.format({ async = false })
  end,
})
