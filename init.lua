-- This is a fork of Kickstart.nvim

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are required (otherwise wrong leader will be used)

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- This configuration is Lua-native. Disable legacy remote-plugin providers so
-- :checkhealth reports only integrations we intentionally support.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

-- [[ Install `lazy.nvim` plugin manager ]]
--    https://github.com/folke/lazy.nvim
--    `:help lazy.nvim.txt` for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-- NOTE: You should make sure your terminal supports this
-- Setting this early for plugins that need it (like colorizer)
vim.o.termguicolors = true

require('lazy').setup({
  -- NOTE: First, some plugins that don't require any configuration

  -- Tim Pope essentials
  'tpope/vim-surround',
  'tpope/vim-repeat',  -- Enable repeating supported plugin maps with "."

  -- Fast labeled navigation within and across windows
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    opts = {},
    keys = {
      { 's', mode = { 'n', 'x', 'o' }, function() require('flash').jump() end, desc = 'Flash jump' },
      { 'S', mode = { 'n', 'x', 'o' }, function() require('flash').treesitter() end, desc = 'Flash treesitter' },
      { 'r', mode = 'o', function() require('flash').remote() end, desc = 'Remote flash' },
      { 'R', mode = { 'o', 'x' }, function() require('flash').treesitter_search() end, desc = 'Treesitter search' },
      { '<c-s>', mode = 'c', function() require('flash').toggle() end, desc = 'Toggle flash search' },
    },
  },

  -- Better search highlighting and preview
  {
    "kevinhwang91/nvim-hlslens",
    config = function()
      require('hlslens').setup()
      -- Show search count in virtual text
      local kopts = {noremap = true, silent = true}
      vim.api.nvim_set_keymap('n', 'n', [[<Cmd>execute('normal! ' . v:count1 . 'n')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', 'N', [[<Cmd>execute('normal! ' . v:count1 . 'N')<CR><Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', '*', [[*<Cmd>lua require('hlslens').start()<CR>]], kopts)
      vim.api.nvim_set_keymap('n', '#', [[#<Cmd>lua require('hlslens').start()<CR>]], kopts)
    end,
  },

  -- Quick file switching
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local harpoon = require("harpoon")
      harpoon:setup()
      
      -- Set up keybindings after harpoon is loaded
      vim.keymap.set("n", "<leader>ha", function() harpoon:list():add() end, { desc = "Harpoon add file" })
      vim.keymap.set("n", "<leader>hh", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon menu" })
      vim.keymap.set("n", "<leader>1", function() harpoon:list():select(1) end, { desc = "Harpoon file 1" })
      vim.keymap.set("n", "<leader>2", function() harpoon:list():select(2) end, { desc = "Harpoon file 2" })
      vim.keymap.set("n", "<leader>3", function() harpoon:list():select(3) end, { desc = "Harpoon file 3" })
      vim.keymap.set("n", "<leader>4", function() harpoon:list():select(4) end, { desc = "Harpoon file 4" })
    end,
  },

  -- Tree view for file structure

  -- Detect tabstop and shiftwidth automatically
  'tpope/vim-sleuth',

  -- Visual undo history
  {
    'mbbill/undotree',
    config = function()
      vim.keymap.set('n', '<leader>u', vim.cmd.UndotreeToggle, { desc = 'Toggle [U]ndo tree' })
    end
  },

  'hashivim/vim-terraform',

  -- "Just works" IDE features
  {
    'NvChad/nvim-colorizer.lua',
    opts = {
      user_default_options = {
        mode = "background",
        tailwind = true,
      },
    }
  },

  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    opts = {
      -- No config needed, just works!
    }
  },

  {
    "RRethy/vim-illuminate",
    config = function()
      -- Automatically highlights other uses of word under cursor
      require('illuminate').configure({
        delay = 100,
        large_file_cutoff = 2000,
      })
    end
  },

  {
    "hedyhli/outline.nvim",
    config = function()
      require("outline").setup({
        -- Ensure j/k work normally
        outline_window = {
          wrap = false,
          show_cursorline = true,
          hide_cursor = false,
        },
        symbols = {
          -- Keep the outline useful with an ordinary, unpatched monospace font.
          icon_fetcher = function(kind) return kind:sub(1, 1) end,
        },
      })
      vim.keymap.set('n', '<leader>o', ':Outline<CR>', { desc = 'Toggle symbols [o]utline' })
    end
  },
  {
    'stevearc/oil.nvim',
    opts = {
      -- Skip confirmation for simple edits
      skip_confirm_for_simple_edits = true,
      
      -- Delete to trash instead of permanently
      delete_to_trash = true,
      
      -- Show more file information
      columns = {
        "permissions",
        "size",
        "mtime",
      },
      
      -- Watch for external file changes
      watch_for_changes = true,
      
      -- View options
      view_options = {
        show_hidden = true,
      },
    },
  },

  -- NOTE: This is where your plugins related to LSP can be installed.
  --  The configuration is done below. Search for lspconfig to find it below.
  {
    -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs to stdpath for neovim
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',

      -- Useful status updates for LSP
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },

      -- Lua dev experience for Neovim config and plugin authoring.
      {
        'folke/lazydev.nvim',
        ft = 'lua',
        opts = {
          library = {
            { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
          },
        },
      },
    },
  },

  {
    'saghen/blink.cmp',
    version = '*',
    event = 'InsertEnter',
    opts = {
      keymap = {
        preset = 'default',
        -- Tab accepts the open menu (the selected item, or the first).
        -- With the menu closed it still jumps a snippet, then inserts a tab.
        ['<Tab>'] = { 'select_and_accept', 'snippet_forward', 'fallback' },
        -- Enter accepts a selected item and does not also insert a newline.
        -- With no selection it is a normal newline.
        ['<CR>'] = { 'accept', 'fallback' },
      },
      completion = { documentation = { auto_show = true } },
      appearance = {
        nerd_font_variant = 'normal',
        kind_icons = require('my.icons').kinds,
      },
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
      },
    },
    opts_extend = { 'sources.default' },
  },

  -- Useful plugin to show you pending keybinds.
  {
    'folke/which-key.nvim',
    opts = {
      icons = { mappings = false },
    },
  },
  {
    -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      -- See `:help gitsigns.txt`
      signs = {
        add = { text = '+' },
        change = { text = '~' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
      },
      on_attach = function(bufnr)
        vim.keymap.set('n', '<leader>hp', require('gitsigns').preview_hunk, { buffer = bufnr, desc = 'Preview git hunk' })

        -- don't override the built-in and fugitive keymaps
        local gs = package.loaded.gitsigns
        vim.keymap.set({ 'n', 'v' }, ']c', function()
          if vim.wo.diff then
            return ']c'
          end
          vim.schedule(function()
            gs.next_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to next hunk' })
        vim.keymap.set({ 'n', 'v' }, '[c', function()
          if vim.wo.diff then
            return '[c'
          end
          vim.schedule(function()
            gs.prev_hunk()
          end)
          return '<Ignore>'
        end, { expr = true, buffer = bufnr, desc = 'Jump to previous hunk' })
      end,
    },
  },
  -- {
  --   "bluz71/vim-nightfly-colors",
  --   priority = 1000, -- load this before all other start plugins
  --   name = "nightfly",
  --   config = function()
  --     vim.cmd.colorscheme 'nightfly'
  --   end,
  -- },
  -- {
  --   "rhysd/vim-color-spring-night",
  --   priority = 1000, -- load this before all other start plugins
  --   name = "spring-night",
  --   config = function()
  --     vim.cmd.colorscheme 'spring-night'
  --   end,
  -- },
  {
    -- Set lualine as statusline
    'nvim-lualine/lualine.nvim',
    -- See `:help lualine.txt`
    config = function()
      require('lualine').setup({
        options = {
          icons_enabled = false,
          theme = 'flexoki',
          component_separators = '|',
          section_separators = '',
          globalstatus = true, -- Single status line for all windows
          always_divide_middle = false,
        },
        sections = {
          lualine_a = {'mode'},
          lualine_b = {'branch', 'diff', 'diagnostics'},
          lualine_c = {
            {
              'filename',
              path = 1, -- relative path
              symbols = {
                modified = ' [+]',
                readonly = ' [RO]',
                unnamed = '[No Name]',
              },
            }
          },
          lualine_x = {'encoding', 'fileformat', 'filetype'},
          lualine_y = {'progress'},
          lualine_z = {'location'}
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = {{'filename', path = 1}},
          lualine_x = {'location'},
          lualine_y = {},
          lualine_z = {}
        },
        winbar = {},
        inactive_winbar = {},
        tabline = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = {
            {
              function()
                local filepath = vim.fn.expand('%:p')
                if filepath == '' then
                  return '[No Name]'
                end
                return filepath
              end,
              color = { fg = '#ffffff', bg = '#1a1a1a', gui = 'bold' },
            }
          },
          lualine_x = {
            {
              function()
                return 'CWD: ' .. vim.fn.getcwd()
              end,
              color = { fg = '#00a0ff', bg = '#1a1a1a', gui = 'bold' },
            }
          },
          lualine_y = {},
          lualine_z = {}
        },
      })
    end,
  },

  {
    -- Add indentation guides even on blank lines
    'lukas-reineke/indent-blankline.nvim',
    -- Enable `lukas-reineke/indent-blankline.nvim`
    -- See `:help ibl`
    main = 'ibl',
    opts = {},
  },

  -- "gc"/"gcc" to comment lines; block mappings are intentionally disabled
  {
    'numToStr/Comment.nvim',
    opts = {
      mappings = {
        basic = false,
        extra = true,
      },
    },
    config = function(_, opts)
      require('Comment').setup(opts)

      local ft = require('Comment.ft')
      ft.set('sh', { '#%s', '#%s' })
      ft.set('bash', { '#%s', '#%s' })
      ft.set('zsh', { '#%s', '#%s' })

      -- Keep linewise comment UX while removing blockwise warning paths.
      vim.keymap.set('n', 'gc', '<Plug>(comment_toggle_linewise)', {
        remap = true,
        desc = 'Comment toggle linewise',
      })
      vim.keymap.set('x', 'gc', '<Plug>(comment_toggle_linewise_visual)', {
        remap = true,
        desc = 'Comment toggle linewise (visual)',
      })
      vim.keymap.set('n', 'gcc', function()
        return vim.v.count == 0 and '<Plug>(comment_toggle_linewise_current)' or '<Plug>(comment_toggle_linewise_count)'
      end, {
        expr = true,
        remap = true,
        desc = 'Comment toggle current line',
      })
    end,
  },

  {
    -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    dependencies = {
      { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
    },
    build = ':TSUpdate',
  },

  -- NOTE: Next Step on Your Neovim Journey: Add/Configure additional "plugins" for kickstart
  --       These are some example plugins that I've included in the kickstart repository.
  --       Uncomment any of the lines below to enable them.
  -- require 'kickstart.plugins.autoformat',
  -- require 'kickstart.plugins.debug',

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    You can use this folder to prevent any conflicts with this init.lua if you're interested in keeping
  --    up-to-date with whatever is in the kickstart repo.
  --    Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  --
  --    For additional information see: https://github.com/folke/lazy.nvim#-structuring-your-plugins
  { import = 'custom.plugins' },
}, {
  -- No configured plugin consumes LuaRocks. Keep health output honest instead
  -- of bootstrapping a second Lua package manager and interpreter.
  rocks = { enabled = false },
})

-- [[ Setting options ]]
-- See `:help vim.o`
-- NOTE: You can change these options as you wish!


-- Highlight the current line
vim.o.cursorline = true

-- Highlight the current column
vim.o.cursorcolumn = true

-- Always show tabline for full file path display
vim.o.showtabline = 2

-- Highlight all search matches
vim.o.hlsearch = true

-- Make line numbers default
vim.wo.number = true

-- Enable mouse mode
vim.o.mouse = 'a'

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.o.clipboard = 'unnamedplus'

-- Enable break indent, make long lines wrap with indentation
vim.o.breakindent = true

-- Save undo history
vim.o.undofile = true

-- Muchos level of undo
vim.o.undolevels = 500

-- Keep a long history of commands
vim.o.history = 5000

-- Limit syntax highlighting on very long lines
vim.o.synmaxcol = 5000

-- Start scrolling a few lines before the border (more context around the cursor)
vim.o.scrolloff = 4

-- Start horizontal scrolling a few columns before the border
vim.o.sidescrolloff = 4

-- Hide mode (e.g. '-- INSERT ----') in the command line because it's in the status line
vim.o.showmode = false

-- Disable the startup intro screen so plain `nvim` starts on a clean empty buffer
vim.opt.shortmess:append 'I'

-- Case-insensitive searching UNLESS \C or capital in search
vim.o.ignorecase = true
vim.o.smartcase = true

-- Wrap long lines by default
vim.o.wrap = true

-- But if you switch from nowrap to wrap, try not to wrap in the middle of words
vim.o.linebreak = true

-- Keep signcolumn on by default
vim.wo.signcolumn = 'yes'

-- Decrease update time
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Set completeopt to have a better completion experience
vim.o.completeopt = 'menuone,noselect'

-- Show vertical lines at common line-length max values
vim.o.colorcolumn = '80,100,120'

-- [[ Basic Keymaps ]]

-- Keymaps for better default experience
-- See `:help vim.keymap.set()`
vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', { silent = true })

-- Remap for dealing with word wrap
vim.keymap.set('n', 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
vim.keymap.set('n', 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })

-- Diagnostic keymaps. jump() is the replacement for the deprecated
-- goto_prev/goto_next. The float on arrival matches what those used to open.
local function diagnostic_jump(count)
  vim.diagnostic.jump({
    count = count,
    on_jump = function()
      vim.diagnostic.open_float({ scope = 'cursor', focus = false })
    end,
  })
end
vim.keymap.set('n', '[d', function() diagnostic_jump(-1) end, { desc = 'Go to previous diagnostic message' })
vim.keymap.set('n', ']d', function() diagnostic_jump(1) end, { desc = 'Go to next diagnostic message' })
vim.keymap.set('n', '<leader>E', vim.diagnostic.open_float, { desc = 'Open floating diagnostic message' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostics list' })

-- Use ctrl-[hjkl] to change the active split
vim.api.nvim_set_keymap('n', '<C-k>', ':wincmd k<CR>', {silent = true})
vim.api.nvim_set_keymap('n', '<C-j>', ':wincmd j<CR>', {silent = true})
vim.api.nvim_set_keymap('n', '<C-h>', ':wincmd h<CR>', {silent = true})
vim.api.nvim_set_keymap('n', '<C-l>', ':wincmd l<CR>', {silent = true})

-- Return to NORMAL with jj
vim.keymap.set('i', 'jj', '<esc>')

-- Exit Terminal mode with Ctrl-Space (easy to press)
vim.keymap.set('t', '<C-Space>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Set terminal scrollback buffer to 100,000 lines (for Claude Code and other terminals)
-- Safe on modern systems, uses ~100-200MB RAM at full capacity
vim.opt.scrollback = 100000

-- Set special characters for things like trailing spaces (trail) end-of-line (eol)
vim.opt.listchars:append({ trail = '·' })
vim.opt.listchars:append({ eol = '$' })
vim.opt.listchars:append({ extends = '→' })

-- Show or hide special characters
vim.keymap.set('n', '<localleader>ts', ':set list!<cr>', { desc = '[T]oggle [s]pecial characters' })


-- Oil.nvim (same key binding as neo-tree)
vim.keymap.set("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
vim.keymap.set("n", "<leader>e", "<CMD>Oil<CR>", { desc = "Open file explorer (Oil)" })

-- Screenshot workflow
vim.keymap.set("n", "<leader>ss", "<CMD>Oil ~/screenshots<CR>", { desc = "Open screenshots directory" })

-- Command to insert the latest screenshot path
vim.api.nvim_create_user_command('LatestScreenshot', function()
  local handle = io.popen("ls -t ~/screenshots/*.png 2>/dev/null | head -1")
  local result = handle:read("*a")
  handle:close()
  local screenshot = result:gsub("\n", "")
  if screenshot ~= "" then
    vim.api.nvim_put({screenshot}, "", true, true)
  else
    vim.notify("No screenshots found", vim.log.levels.WARN)
  end
end, { desc = "Insert path of latest screenshot" })

-- Command to copy latest screenshot path to clipboard
vim.api.nvim_create_user_command('CopyLatestScreenshot', function()
  local handle = io.popen("ls -t ~/screenshots/*.png 2>/dev/null | head -1")
  local result = handle:read("*a")
  handle:close()
  local screenshot = result:gsub("\n", "")
  if screenshot ~= "" then
    vim.fn.setreg("+", screenshot)
    vim.notify("Copied: " .. screenshot)
  else
    vim.notify("No screenshots found", vim.log.levels.WARN)
  end
end, { desc = "Copy latest screenshot path to clipboard" })


-- Add confirmation for window quit to prevent accidental closing
vim.keymap.set('n', '<C-w>q', function()
  local choice = vim.fn.confirm("Close this window?", "&Yes\n&No", 2)
  if choice == 1 then
    vim.cmd('quit')
  end
end, { desc = 'Quit window with confirmation' })

-- Also protect C-w C-q (holding Ctrl while pressing q)
vim.keymap.set('n', '<C-w><C-q>', function()
  local choice = vim.fn.confirm("Close this window?", "&Yes\n&No", 2)
  if choice == 1 then
    vim.cmd('quit')
  end
end, { desc = 'Quit window with confirmation' })

-- [[ Highlight on yank ]]
-- See `:help vim.hl.hl_op()`
local highlight_group = vim.api.nvim_create_augroup('YankHighlight', { clear = true })
vim.api.nvim_create_autocmd('TextYankPost', {
  callback = function()
    vim.hl.hl_op()
  end,
  group = highlight_group,
  pattern = '*',
})

-- [[ Set defaults for new empty buffers ]]
local empty_buffer_group = vim.api.nvim_create_augroup('EmptyBufferDefaults', { clear = true })
vim.api.nvim_create_autocmd('BufEnter', {
  callback = function()
    -- Check if this is a new empty buffer
    local buf = vim.api.nvim_get_current_buf()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local is_empty = #lines == 1 and lines[1] == ''
    local has_name = vim.api.nvim_buf_get_name(buf) ~= ''
    
    -- Only apply to unnamed empty buffers
    if is_empty and not has_name then
      vim.bo.filetype = 'markdown'
      vim.wo.wrap = true
      vim.wo.spell = true
    end
  end,
  group = empty_buffer_group,
  pattern = '*',
})

-- A scratch note has no filename, so marksman stays detached (see tooling.lua).
-- :write on an unnamed buffer does not fire BufFilePost, so re-check on write
-- and on :file / :saveas. Skip the hook when marksman is already attached.
vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufFilePost' }, {
  callback = function(ev)
    local name = vim.api.nvim_buf_get_name(ev.buf)
    local unsafe = name == '' or name:match('^%a[%w+.-]+://')
    if vim.bo[ev.buf].filetype ~= 'markdown' or unsafe then
      if unsafe then
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf, name = 'marksman' })) do
          vim.lsp.buf_detach_client(ev.buf, client.id)
        end
      end
      return
    end
    if vim.lsp.get_clients({ bufnr = ev.buf, name = 'marksman' })[1] then
      return
    end
    vim.api.nvim_buf_call(ev.buf, function()
      pcall(vim.api.nvim_exec_autocmds, 'FileType', { group = 'nvim.lsp.enable' })
    end)
  end,
  group = empty_buffer_group,
})

-- [[ Set .mdx files as markdown ]]
vim.api.nvim_create_autocmd({'BufRead', 'BufNewFile'}, {
  pattern = '*.mdx',
  command = 'set filetype=markdown',
})

-- [[ Set large scrollback for terminal buffers ]]
vim.api.nvim_create_autocmd('TermOpen', {
  callback = function()
    -- 100k lines uses ~100-200MB RAM when full
    vim.opt_local.scrollback = 100000
  end,
  desc = 'Set large scrollback buffer for terminals',
})

-- [[ Configure Snacks Picker ]]
local function project_root()
  local bufname = vim.api.nvim_buf_get_name(0)
  local start = bufname ~= '' and vim.fs.dirname(bufname) or vim.uv.cwd()
  return vim.fs.root(start, { '.git', '.hg', '.svn' }) or vim.uv.cwd()
end

vim.keymap.set('n', '<leader>?', function() Snacks.picker.recent() end, { desc = '[?] Find recently opened files' })
vim.keymap.set('n', '<leader><space>', function() Snacks.picker.buffers() end, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader><leader>', function() require('snacks').dashboard() end, { desc = 'Dashboard' })
vim.keymap.set('n', '<leader>/', function() Snacks.picker.lines() end, { desc = '[/] Fuzzily search in current buffer' })

vim.keymap.set('n', '<leader>ff', function() Snacks.picker.files({ cwd = project_root() }) end, { desc = '[F]ind [F]iles' })
vim.keymap.set('n', '<leader>fp', function() Snacks.picker.projects() end, { desc = '[F]ind [P]rojects' })
vim.keymap.set('n', '<leader>gf', function() Snacks.picker.git_files({ cwd = project_root() }) end, { desc = 'Search [G]it [F]iles' })
vim.keymap.set('n', '<leader>sf', function() Snacks.picker.files({ cwd = project_root() }) end, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>sh', function() Snacks.picker.help() end, { desc = '[S]earch [H]elp' })
vim.keymap.set({ 'n', 'x' }, '<leader>sw', function() Snacks.picker.grep_word({ cwd = project_root() }) end, { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sg', function() Snacks.picker.grep({ cwd = project_root() }) end, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader>sG', function() Snacks.picker.grep({ cwd = project_root() }) end, { desc = '[S]earch by [G]rep on project root' })
vim.keymap.set('n', '<leader>sd', function() Snacks.picker.diagnostics() end, { desc = '[S]earch [D]iagnostics' })
vim.keymap.set('n', '<leader>sr', function() Snacks.picker.resume() end, { desc = '[S]earch [R]esume' })

-- [[ Configure Treesitter ]]
-- See `:help nvim-treesitter`

local tooling = require 'my.tooling'
local treesitter_parsers = tooling.treesitter_parsers

require('nvim-treesitter').setup {}

-- Install missing parsers after the first interactive render. Headless jobs
-- should request and await the exact parsers they need instead of starting a
-- fleet of asynchronous downloads on exit.
if #vim.api.nvim_list_uis() > 0 then
  vim.defer_fn(function()
    require('nvim-treesitter').install(treesitter_parsers)
  end, 0)
end

-- Neovim 0.12 owns highlighting; nvim-treesitter supplies compatible parsers,
-- queries, and its experimental indent expression.
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Enable Tree-sitter highlighting and indentation when a parser exists',
  callback = function(args)
    if vim.b[args.buf].treesitter_highlight_disabled then
      return
    end

    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

-- jsonc uses the JSON grammar; the rewritten plugin no longer ships a
-- duplicate jsonc parser.
vim.treesitter.language.register('json', 'jsonc')

require('nvim-treesitter-textobjects').setup {
  select = { lookahead = true },
  move = { set_jumps = true },
}

local function map_ts_select(keys, query, description)
  vim.keymap.set({ 'x', 'o' }, keys, function()
    require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
  end, { desc = description })
end

map_ts_select('aa', '@parameter.outer', 'Around parameter')
map_ts_select('ia', '@parameter.inner', 'Inside parameter')
map_ts_select('af', '@function.outer', 'Around function')
map_ts_select('if', '@function.inner', 'Inside function')
map_ts_select('ac', '@class.outer', 'Around class')
map_ts_select('ic', '@class.inner', 'Inside class')

local function map_ts_move(keys, method, query, description)
  vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
    require('nvim-treesitter-textobjects.move')[method](query, 'textobjects')
  end, { desc = description })
end

map_ts_move(']m', 'goto_next_start', '@function.outer', 'Next function start')
map_ts_move(']]', 'goto_next_start', '@class.outer', 'Next class start')
map_ts_move(']M', 'goto_next_end', '@function.outer', 'Next function end')
map_ts_move('][', 'goto_next_end', '@class.outer', 'Next class end')
map_ts_move('[m', 'goto_previous_start', '@function.outer', 'Previous function start')
map_ts_move('[[', 'goto_previous_start', '@class.outer', 'Previous class start')
map_ts_move('[M', 'goto_previous_end', '@function.outer', 'Previous function end')
map_ts_move('[]', 'goto_previous_end', '@class.outer', 'Previous class end')

vim.keymap.set('n', ']a', function()
  require('nvim-treesitter-textobjects.swap').swap_next '@parameter.inner'
end, { desc = 'Swap with next parameter' })
vim.keymap.set('n', '[a', function()
  require('nvim-treesitter-textobjects.swap').swap_previous '@parameter.inner'
end, { desc = 'Swap with previous parameter' })

-- nvim-treesitter main no longer implements incremental selection. Flash
-- provides its recommended successor while preserving the existing keys.
vim.keymap.set({ 'n', 'x', 'o' }, '<C-Space>', function()
  require('flash').treesitter {
    actions = {
      ['<C-Space>'] = 'next',
      ['<M-Space>'] = 'prev',
      ['<BS>'] = 'prev',
    },
  }
end, { desc = 'Tree-sitter incremental selection' })

-- [[ Configure LSP ]]
--  This function gets run when an LSP connects to a particular buffer.
local on_attach = function(_, bufnr)
  -- NOTE: Remember that lua is a real programming language, and as such it is possible
  -- to define small helper and utility functions so you don't have to repeat yourself
  -- many times.
  --
  -- In this case, we create a function that lets us more easily define mappings specific
  -- for LSP related items. It sets the mode, buffer and description for us each time.
  local nmap = function(keys, func, desc)
    if desc then
      desc = 'LSP: ' .. desc
    end

    vim.keymap.set('n', keys, func, { buffer = bufnr, desc = desc })
  end

  nmap('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
  nmap('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')

  nmap('gd', function() Snacks.picker.lsp_definitions() end, '[G]oto [D]efinition')
  nmap('gr', function() Snacks.picker.lsp_references() end, '[G]oto [R]eferences')
  nmap('gI', function() Snacks.picker.lsp_implementations() end, '[G]oto [I]mplementation')
  nmap('<leader>D', function() Snacks.picker.lsp_type_definitions() end, 'Type [D]efinition')
  nmap('<leader>ds', function() Snacks.picker.lsp_symbols() end, '[D]ocument [S]ymbols')
  nmap('<leader>ws', function() Snacks.picker.lsp_workspace_symbols() end, '[W]orkspace [S]ymbols')

  -- See `:help K` for why this keymap
  nmap('K', vim.lsp.buf.hover, 'Hover Documentation')
  nmap('gK', vim.lsp.buf.signature_help, 'Signature Documentation')

  -- Lesser used LSP functionality
  nmap('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')
  nmap('<leader>wa', vim.lsp.buf.add_workspace_folder, '[W]orkspace [A]dd Folder')
  nmap('<leader>wr', vim.lsp.buf.remove_workspace_folder, '[W]orkspace [R]emove Folder')
  nmap('<leader>wl', function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, '[W]orkspace [L]ist Folders')

  -- Add format keymap
  nmap('<leader>cf', vim.lsp.buf.format, '[C]ode [F]ormat')
  
  -- Create a command `:Format` local to the LSP buffer
  vim.api.nvim_buf_create_user_command(bufnr, 'Format', function(_)
    vim.lsp.buf.format()
  end, { desc = 'Format current buffer with LSP' })
end

-- document existing key chains
require('which-key').add({
  { "<leader>c", group = "Code" },
  { "<leader>c_", hidden = true },
  { "<leader>d", group = "Document" },
  { "<leader>d_", hidden = true },
  { "<leader>f", group = "Find Files" },
  { "<leader>f_", hidden = true },
  { "<leader>g", group = "Git" },
  { "<leader>g_", hidden = true },
  { "<leader>r", group = "Rename" },
  { "<leader>r_", hidden = true },
  { "<leader>s", group = "Search" },
  { "<leader>s_", hidden = true },
  { "<leader>w", group = "Workspace" },
  { "<leader>w_", hidden = true },
  { "<leader>h", group = "Harpoon" },
  { "<leader>h_", hidden = true },
  { "<leader>b", group = "Buffer" },
  { "<leader>b_", hidden = true },
  { "<leader>n", group = "Notes/Snippets" },
  { "<leader>n_", hidden = true },
  { "<leader>t", group = "Theme" },
  { "<leader>t_", hidden = true },
  { "<leader>1", hidden = true }, -- Hide harpoon file 1
  { "<leader>2", hidden = true }, -- Hide harpoon file 2
  { "<leader>3", hidden = true }, -- Hide harpoon file 3
  { "<leader>4", hidden = true }, -- Hide harpoon file 4
  { "-", desc = "Oil - File Manager" },
  { "<leader>e", desc = "Oil File Explorer" },
  { "<leader>u", desc = "Toggle Gundo Tree" },
  { "<leader>o", desc = "Toggle Outline" },
  { "<leader>z", desc = "Zen Mode" },
  { "<leader>?", desc = "Recent Files" },
  { "<leader><space>", desc = "Open Buffers" },
  { "<leader>/", desc = "Search Current Buffer" }
})

require('mason').setup()
local mason_lspconfig = require 'mason-lspconfig'

-- Enable the following language servers
--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
--
--  Add any additional override configuration in the following tables. They will be passed to
--  the `settings` field of the server config. You must look up that documentation yourself.
--
--  If you want to override the default filetypes that your language server will attach to you can
--  define the property 'filetypes' to the map in question.
local servers = tooling.lsp_servers

-- Setup basic LSP capabilities
local capabilities = vim.lsp.protocol.make_client_capabilities()
local blink_ok, blink = pcall(require, 'blink.cmp')
if blink_ok then
  capabilities = blink.get_lsp_capabilities(capabilities)
end

mason_lspconfig.setup {
  ensure_installed = vim.tbl_keys(servers),
  -- Configuration and enablement below are explicit and also cover servers
  -- installed outside Mason without allowing surprise auto-enabled servers.
  automatic_enable = false,
}

vim.lsp.config('*', {
  capabilities = capabilities,
  on_attach = on_attach,
})

for server_name, server_config in pairs(servers) do
  vim.lsp.config(server_name, server_config)
end

vim.lsp.enable(vim.tbl_keys(servers))


-- Create a namespace for extmarks
local ns_id = vim.api.nvim_create_namespace('blingWordHighlights')

_G.blingWord = function(n)
    -- Yank the current word into the z register and retrieve it
    vim.cmd('normal! "zyiw')
    local word = vim.fn.getreg('z')

    -- Escape the word for use in a Lua pattern
    local escaped_word = vim.pesc(word)

    -- Function to apply highlighting in a buffer
    local function applyHighlight(buf)
        -- Clear existing extmarks in this namespace
        vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)

        -- Search for the word in the buffer and apply extmarks
        local line_count = vim.api.nvim_buf_line_count(buf)
        for line = 0, line_count - 1 do
            local text = vim.api.nvim_buf_get_lines(buf, line, line + 1, false)[1]
            for index in string.gmatch(text, '()' .. escaped_word .. '()') do
                -- -1 because Lua indexing is 1-based and Neovim API expects 0-based indexing
                vim.api.nvim_buf_set_extmark(buf, ns_id, line, index - 1, {
                    end_line = line,
                    end_col = index - 1 + #word,
                    hl_group = 'BlingWord' .. n
                })
            end
        end
    end

    -- Iterate over all windows in the current tab
    for _, win_id in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf_id = vim.api.nvim_win_get_buf(win_id)
        -- Check if the buffer is loaded to avoid processing unloaded buffers
        if vim.api.nvim_buf_is_loaded(buf_id) then
            applyHighlight(buf_id)
        end
    end
end

-- Key mappings
vim.api.nvim_set_keymap('n', '<localleader>h0', ':lua vim.fn.clearmatches()<CR>:noh<CR>', { noremap = true, silent = true })
for i = 1, 6 do
    vim.api.nvim_set_keymap('n', '<localleader>h' .. i, ':lua blingWord(' .. i .. ')<CR>', { noremap = true, silent = true })
end

-- Safety toggle for Tree-sitter highlighting if issues occur.
vim.keymap.set('n', '<localleader>th', function()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.b[bufnr].treesitter_highlight_disabled then
    vim.b[bufnr].treesitter_highlight_disabled = false
    pcall(vim.treesitter.start, bufnr)
  else
    vim.b[bufnr].treesitter_highlight_disabled = true
    vim.treesitter.stop(bufnr)
  end
end, { desc = 'Toggle TS highlight for this buffer' })


-- Highlight definitions
local colors = {
    '#6eff81', -- Neon Lime Green
    '#ff75ba', -- Hot Pink
    '#70f8ff', -- Electric Blue
    '#ffff73', -- Bright Yellow
    '#f7554f', -- Vivid Orange
    '#cf65fc'  -- Radiant Purple
}
for i, color in ipairs(colors) do
    vim.api.nvim_command('highlight def BlingWord' .. i .. ' guifg=#000000 ctermfg=16 guibg=' .. color .. ' ctermbg=' .. i + 213)
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
