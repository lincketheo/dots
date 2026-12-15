require('plugins.java').setup({
  jdtls_bin       = vim.fn.expand('~/Development/builds/jdtls/bin/jdtls'),
  java_debug_glob = false,
  java_test_glob  = false,
  lombok_jar      = vim.fn.expand('~/.local/share/java/lombok.jar'),
})
