local M = {}

M.required_executables = {
  'fd',
  'git',
  'node',
  'rg',
  'shfmt',
  'tree-sitter',
}

M.lsp_servers = {
  bashls = {},
  gopls = {},
  jsonls = {},
  lua_ls = {
    settings = {
      Lua = {
        workspace = { checkThirdParty = false },
        telemetry = { enable = false },
      },
    },
  },
  marksman = {
    -- Marksman parses document URIs with System.Uri and treats a bad one as fatal
    -- (exit 1, "The hostname could not be parsed"). Two buffer names produce those
    -- URIs: an unnamed scratch note (Neovim sends "file://"), and any non-file
    -- name such as "https://", "zipfile://", or "oil://". A real markdown path
    -- still attaches, using the same root markers as nvim-lspconfig.
    root_dir = function(bufnr, on_dir)
      local name = vim.api.nvim_buf_get_name(bufnr)
      if name == '' or name:match('^%a[%w+.-]+://') then
        return
      end
      on_dir(vim.fs.root(bufnr, { '.marksman.toml', '.git' }))
    end,
  },
  rust_analyzer = {},
  ts_ls = {},
  yamlls = {},
}

M.treesitter_parsers = {
  -- Programming languages
  'c', 'cpp', 'c_sharp', 'go', 'lua', 'python', 'rust', 'tsx', 'javascript',
  'typescript', 'php', 'perl', 'zig', 'svelte',

  -- Documentation and config
  'vimdoc', 'vim', 'markdown', 'markdown_inline', 'latex', 'mermaid',

  -- Shell and system
  'bash', 'awk', 'powershell', 'ssh_config', 'passwd',

  -- Git
  'diff', 'git_rebase', 'gitcommit', 'gitignore', 'gitattributes', 'git_config',

  -- Data formats
  'json', 'json5', 'yaml', 'toml', 'xml', 'csv', 'graphql', 'jq',

  -- Web
  'html', 'css', 'scss', 'http', 'nginx', 'caddy',

  -- DevOps and cloud
  'dockerfile', 'terraform', 'helm', 'bicep',

  -- Build tools and package managers
  'make', 'cmake', 'requirements', 'pymanifest', 'editorconfig',

  -- Go ecosystem
  'gomod', 'gosum', 'gowork', 'gotmpl', 'goctl',

  -- Documentation
  'jsdoc', 'luadoc', 'godot_resource',

  -- Other
  'sql', 'regex', 'printf', 'gpg',
}

return M
