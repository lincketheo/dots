local M = {}

local log_path = vim.fn.stdpath('log') .. '/jdtls.log'

--- Append a timestamped message to the jdtls log file.
--- @param msg string
local function log(msg)
  local f = io.open(log_path, 'a')
  if f then
    f:write(os.date('%Y-%m-%d %H:%M:%S') .. ' ' .. msg .. '\n')
    f:close()
  end
end

--- Resolve plugin jars for java-debug and java-test from vscode-server extensions.
--- @return string[] list of absolute jar paths to pass as jdtls bundles
local function find_bundles()
  local bundles = {}

  -- dap support plugin
  local java_debug = '~/.vscode-server/extensions/vscjava.vscode-java-debug-0.59.0/server/com.microsoft.java.debug.plugin-*.jar'
  local debug_jar = vim.split(vim.fn.glob(java_debug), '\n', { trimempty = true })

  -- test support plugin
  local java_test = '~/.vscode-server/extensions/vscjava.vscode-java-test-0.46.0/server/com.microsoft.java.test.plugin-*.jar'
  local test_plugin = vim.split(vim.fn.glob(java_test), '\n', { trimempty = true })

  -- Verify that there's 1 and only 1
  if #debug_jar ~= 1 or #test_plugin ~=1 then
    vim.notify('jdtls: expected 1 debug and test jar, check the jars', vim.log.levels.WARN)
  end

  log('debug_jar=' .. vim.inspect(debug_jar))
  log('test_plugin=' .. vim.inspect(test_plugin))

  -- expand the bundles
  vim.list_extend(bundles, debug_jar)
  vim.list_extend(bundles, test_plugin)

  return bundles
end

--- Called by jdtls when it attaches to a buffer. Sets up DAP and keymaps.
--- @param _client vim.lsp.Client
--- @param bufnr integer
local function on_attach(_client, bufnr)
  local jdtls = require('jdtls')

  jdtls.setup_dap({ hotcodereplace = 'auto' })
  if jdtls.setup_dap_main_class_configs then
    jdtls.setup_dap_main_class_configs()
  end

  local opts = { noremap = true, silent = true, buffer = bufnr }

  -- Navigation
  vim.keymap.set('n', 'gd',  vim.lsp.buf.definition,      opts)
  vim.keymap.set('n', 'gD',  vim.lsp.buf.declaration,     opts)
  vim.keymap.set('n', 'gi',  vim.lsp.buf.implementation,  opts)
  vim.keymap.set('n', 'gr',  vim.lsp.buf.references,      opts)
  vim.keymap.set('n', 'gt',  vim.lsp.buf.type_definition, opts)

  -- Info
  vim.keymap.set('n', 'K',          vim.lsp.buf.hover,          opts)
  vim.keymap.set('i', '<C-k>',      vim.lsp.buf.signature_help, opts)

  -- Actions
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename,        opts)
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action,   opts)
  vim.keymap.set('v', '<leader>ca', vim.lsp.buf.code_action,   opts)
  vim.keymap.set('n', '<leader>q',  vim.diagnostic.setloclist, opts)
  vim.keymap.set('n', 'F', function() vim.lsp.buf.format({ async = true }) end, opts)
  vim.keymap.set('v', 'F', function() vim.lsp.buf.format({ async = true }) end, opts)

  -- jdtls refactors
  vim.keymap.set('n', '<leader>jo', jdtls.organize_imports,                    opts)
  vim.keymap.set('n', '<leader>jv', jdtls.extract_variable,                    opts)
  vim.keymap.set('v', '<leader>jv', function() jdtls.extract_variable(true) end, opts)
  vim.keymap.set('n', '<leader>jc', jdtls.extract_constant,                    opts)
  vim.keymap.set('n', '<leader>jm', jdtls.extract_method,                      opts)
  vim.keymap.set('v', '<leader>jm', function() jdtls.extract_method(true) end,   opts)
  vim.keymap.set('n', '<leader>jt', jdtls.test_nearest_method, opts)
  vim.keymap.set('n', '<leader>jT', jdtls.test_class,          opts)
  vim.keymap.set('n', '<leader>jd', jdtls.test_nearest_method, opts)
end

--- Start or attach jdtls for the current buffer. Called from ftplugin/java.lua.
function M.setup()
  local jdtls = require('jdtls')

  -- jdtls location
  local jdtls_bin = vim.fn.expand('~/.vscode-server/extensions/redhat.java-1.56.0-linux-x64/server/bin/jdtls')

  -- Lombok needed for javaagent to introspect annotations
  local lombok_jar = vim.fn.expand('~/.local/share/java/lombok.jar')

  -- get bundles for jdtls
  local bundles = find_bundles()

  -- indicates the root of the project
  local root_markers = { 'settings.gradle', 'settings.gradle.kts', 'pom.xml', '.git' }
  local root_dir = vim.fs.root(0, root_markers)
  log(' root_dir=' .. vim.inspect(root_dir))
  if not root_dir then
    log('WARN: no project root found')
    return
  end

  -- name of the project 
  local project_name = vim.fn.fnamemodify(root_dir, ':t')
  local workspace = vim.fn.stdpath('cache') .. '/jdtls-workspace/' .. project_name
  log(' workspace=' .. workspace)

  -- add cmp
  local cmp_caps = require('cmp_nvim_lsp').default_capabilities()

  local config = {
    cmd = {
      jdtls_bin,
      '--jvm-arg=-javaagent:' .. lombok_jar,
      '-data', workspace,
    },
    root_dir = root_dir,
    settings = {
      java = {
        format = { enabled = true },
        saveActions = { organizeImports = true },
        completion = {
          favoriteStaticMembers = {
            'org.junit.Assert.*',
            'org.junit.jupiter.api.Assertions.*',
            'org.mockito.Mockito.*',
          },
        },
      },
    },
    capabilities = cmp_caps,
    init_options = {
      bundles = bundles,
    },
    on_attach = on_attach,
  }

  jdtls.start_or_attach(config)
end

return M
