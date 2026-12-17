local server = { 'ts_ls', 'eslint', 'cssls', 'lua_ls', 'emmet_ls', 'pyright', 'html', 'omnisharp', 'clangd', 'jsonls', 'terraformls', 'docker_compose_language_service', 'bashls','rust_analyzer', 'vimls', 'snyk_ls', 'biome', 'cfn-lint', 'gopls', 'lemminx', 'yamlls', 'arduino_language_server' }

local lspconfig = require('lspconfig')
local toggle_config = require('toggle-configurations')

require('mason').setup {
	ensure_installed = server,
	automatic_installation = true
}
require('mason-lspconfig').setup()

vim.lsp.config('jdtls', {
  filetypes = { 'java' },
  root_dir = vim.loop.cwd(),
})
vim.lsp.enable('jdtls')

vim.lsp.config('ts_ls', {
	filetypes = { 'typescript', 'typescriptreact', 'javascript', 'typescript.tsx', 'javascriptreact' },
	root_dir = vim.loop.cwd(),
})
vim.lsp.enable('ts_ls')

vim.lsp.config('lemminx', {
  filetypes = { 'xml', 'xsd', 'wsdl', 'svg' },
  root_dir = vim.loop.cwd(),
})
vim.lsp.enable('lemminx')

vim.lsp.config('gopls', {
  default_config = {
    cmd = { 'gopls' },
    filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
    root_dir = function(fname)
      local mod_cache = '/root/go/pkg/mod'
      -- see: https://github.com/neovim/nvim-lspconfig/issues/804
      if not mod_cache then
        local result = vim.lspconfig.async.run_command 'go env GOMODCACHE'
        if result and result[1] then
          mod_cache = vim.trim(result[1])
        end
      end
      if fname:sub(1, #mod_cache) == mod_cache then
        local clients = vim.lsp.get_clients { name = 'gopls' }
        if #clients > 0 then
          return clients[#clients].config.root_dir
        end
      end
      return vim.lspconfig.util.root_pattern 'go.work'(fname) or vim.lspconfig.util.root_pattern('go.mod', '.git')(fname)
    end,
    single_file_support = true,
  },
})
vim.lsp.enable('gopls')

vim.lsp.config('rust_analyzer', {
  cmd = { 'rust-analyzer' },
  filetypes = { 'rust' },
  root_dir = vim.loop.cwd(),
})
vim.lsp.enable('rust_analyzer')

vim.lsp.enable('vimls')
vim.lsp.config('clangd', {
  cmd = { 'clangd' },
  filetypes = { 'c', 'h' },
});
vim.lsp.enable('clangd')
vim.lsp.enable('bashls')
vim.lsp.enable('terraformls')

vim.lsp.config('eslint', {
  root_dir = lspconfig.util.root_pattern('.eslintrc.js', '.eslintrc.cjs', '.eslintrc.yaml', '.eslintrc.yml', '.eslintrc.json', 'package.json', '.git'),
})
vim.lsp.enable('eslint')

vim.lsp.enable('cssls')

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = {
        version = 'LuaJIT',
      },
      diagnositics = {
        globals = {
          'vim',
          'require',
        }
      },
      workspace = {
        library = vim.api.nvim_get_runtime_file('', true),
        checkThirdParty = false,
      }
    }
  }
})
vim.lsp.enable('lua_ls')

vim.lsp.enable('yamlls')
vim.lsp.config('yamlls', {
  -- Don't start the language server for template.yaml files, since they are SAM templates
  -- The cfn-lsp language server will handle those files instead
  root_dir = function(bufnr, on_dir)
    local filename = vim.api.nvim_buf_get_name(bufnr)
    if filename:match("template.*%.yaml$") then
      return nil
    end
    return on_dir(vim.fn.getcwd())
  end,
})

vim.lsp.enable('emmet_ls')
vim.lsp.enable('pyright')
vim.lsp.enable('html')
vim.lsp.enable('omnisharp')

vim.lsp.enable('jsonls')
vim.lsp.enable('docker_compose_language_service')

vim.lsp.config('arduino_language_server', {
  cmd = {
    "arduino-language-server",
    "-cli-config", vim.fn.expand("~/.arduino15/arduino-cli.yaml"),
    "-cli", "arduino-cli",
    "-fqbn", "arduino:avr:uno",
    "-clangd", "clangd",
  },
  filetypes = { "arduino" },
})
vim.lsp.enable('arduino_language_server')

-- Formatters
vim.lsp.config('biome', {
  filetypes = { 'typescript', 'typescriptreact', 'javascript', 'typescript.tsx', 'javascriptreact', 'json', 'jsonc' },
})
vim.lsp.enable('biome')

-- Check CloudFormation LSP server exists
local cfn_lsp_path = vim.fn.stdpath('data') .. '/custom-lsp/cfn-lsp/cfn-lsp-server-standalone.js'
if vim.uv.fs_stat(cfn_lsp_path) then
  vim.lsp.config('cfn-lsp', {
      cmd = { "node", cfn_lsp_path, '--stdio' },
      filetypes = { 'yaml' },
      root_dir = function(bufnr, on_dir)
        local filename = vim.api.nvim_buf_get_name(bufnr)
        if not filename:match("template.*%.yaml$") then
          return nil
        end
        return on_dir(vim.fn.getcwd())
      end,
  })
  vim.lsp.enable('cfn-lsp')
end

vim.diagnostic.jump({ severity = vim.diagnostic.severity.ERROR, count = 1 })

-- LSP keybindings
vim.api.nvim_create_autocmd({ 'LspAttach' }, {
	callback = function(event)
		local opts = { buffer = event.buf }
    vim.keymap.set('n', ']o', vim.diagnostic.open_float, opts)
    vim.keymap.set('n', '[e', function() vim.diagnostic.jump({ count = -1 }) end, opts)
    vim.keymap.set('n', ']e', function () vim.diagnostic.jump({ count = 1 }) end, opts)
    vim.keymap.set('n', '[E', function () vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR }) end, opts)
    vim.keymap.set('n', ']E', function () vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR }) end, opts)
    vim.keymap.set('n', ']gd', function() vim.lsp.buf.definition({ jump_type='tab', reuse_win=true, }) end, opts)
    vim.keymap.set('n', ']gD', function() vim.lsp.buf.definition({ jump_type='tabn', reuse_win=true, }) end, opts)
		vim.keymap.set('n', ']gr', function() vim.lsp.buf.references({ jump_type='tab', reuse_win=true, includeDeclaration=false }) end, opts)
		vim.keymap.set('n', ']gi', function() vim.lsp.buf.implementation({ jump_type='tab', reuse_win=true }) end, opts)
		vim.keymap.set('n', ']act', vim.lsp.buf.code_action, opts)
    vim.keymap.set('n', ']rn', vim.lsp.buf.rename, opts)
    vim.keymap.set('n', ']tc', function() vim.cmd('tabo') end)
    if toggle_config.is_copilot_enabled() then
      vim.keymap.set('n', ']H', function() vim.cmd('CopilotChatToggle') end, opts)
    end
	end
})
