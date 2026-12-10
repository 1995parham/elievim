local config = {}

-- Paths/patterns to exclude from format-on-save
local format_exclude_patterns = {
  'nobitex/core',
}

-- config server in this function
function config.init()
  require('modules.lsp.on-attach')

  -- Modern declarative diagnostic config (Neovim 0.11+)
  vim.diagnostic.config({
    virtual_text = {
      prefix = '●',
      spacing = 4,
      source = 'if_many',
    },
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = '',
        [vim.diagnostic.severity.WARN] = '',
        [vim.diagnostic.severity.INFO] = '',
        [vim.diagnostic.severity.HINT] = '',
      },
      numhl = {
        [vim.diagnostic.severity.ERROR] = 'DiagnosticSignError',
        [vim.diagnostic.severity.WARN] = 'DiagnosticSignWarn',
      },
    },
    underline = true,
    update_in_insert = false,
    severity_sort = true,
    virtual_lines = false,
    float = {
      source = true,
    },
  })

  -- Toggle virtual_lines diagnostics (shows full diagnostic text below the line)
  vim.keymap.set('n', '<leader>uv', function()
    local current = vim.diagnostic.config().virtual_lines
    vim.diagnostic.config({ virtual_lines = not current })
  end, { desc = 'Toggle diagnostic virtual lines' })

  -- Show LSP progress as progress messages, which ui2 displays (`:h progress-message`).
  vim.api.nvim_create_autocmd('LspProgress', {
    group = vim.api.nvim_create_augroup('lsp_progress', { clear = true }),
    callback = function(ev)
      local value = ev.data.params.value
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      vim.api.nvim_echo({ { value.message or 'done' } }, false, {
        id = 'lsp.' .. ev.data.client_id .. '.' .. ev.data.params.token,
        kind = 'progress',
        source = client and client.name or 'vim.lsp',
        title = value.title,
        status = value.kind ~= 'end' and 'running' or 'success',
        percent = value.percentage,
      })
    end,
  })

  vim.lsp.log.set_level('warn')

  local servers = require('modules.lsp.servers')

  -- A mapping from lsp server name to the executable name
  -- for those servers that are not installed using mason.
  local enabled_lsp_servers = {
    ruff = 'ruff',
  }

  for server_name, lsp_executable in pairs(enabled_lsp_servers) do
    if vim.fn.executable(lsp_executable) == 1 then
      if servers[server_name] then
        vim.lsp.config(server_name, servers[server_name]())
      end
      vim.lsp.enable(server_name)
    end
  end
end

config.mason = {}

function config.mason.setup()
  require('mason').setup({
    -- The provider implementations to use for resolving package metadata (latest version, available versions, etc.).
    -- Accepts multiple entries, where later entries will be used as fallback should prior providers fail.
    -- Builtin providers are:
    --   - mason.providers.registry-api (default) - uses the https://api.mason-registry.dev API
    --   - mason.providers.client                 - uses only client-side tooling to resolve metadata
    providers = {
      'mason.providers.client',
    },

    pip = {
      -- Whether to upgrade pip to the latest version in the virtual environment before installing packages.
      upgrade_pip = true,

      -- These args will be added to `pip install` calls. Note that setting extra args might impact intended behavior
      -- and is not recommended.
      --
      -- Example: { "--proxy", "https://proxyserver" }
      install_args = {
        '--pre',
      },
    },

    ui = {
      icons = {
        package_installed = '✓',
        package_pending = '➜',
        package_uninstalled = '✗',
      },
    },
  })
end

function config.mason.installer()
  local packages = require('modules.lsp.mason-packages')

  require('mason-tool-installer').setup({
    -- a list of all tools you want to ensure are installed upon
    -- start; they should be the names Mason uses for each tool
    ensure_installed = packages.all(),

    -- if set to true this will check each tool for updates. If updates
    -- are available the tool will be updated. This setting does not
    -- affect :MasonToolsUpdate or :MasonToolsInstall.
    -- Default: false
    auto_update = false,

    -- automatically install / update on startup. If set to false nothing
    -- will happen on startup. You can use :MasonToolsInstall or
    -- :MasonToolsUpdate to install tools and check for updates.
    -- Default: true
    run_on_start = true,

    -- set a delay (in ms) before the installation starts. This is only
    -- effective if run_on_start is set to true.
    -- e.g.: 5000 = 5 second delay, 10000 = 10 second delay, etc...
    -- Default: 0
    start_delay = 3000, -- 3 second delay
  })
end

function config.mason.lspconfig()
  -- https://github.com/williamboman/mason-lspconfig.nvim#configuration
  local servers = require('modules.lsp.servers')

  require('mason-lspconfig').setup({
    automatic_enable = false,
    ensure_installed = {},
  })

  -- servers that another one replaced. a machine may still have the old package in mason, and
  -- two typescript servers on one buffer answer everything twice.
  local replaced = { ts_ls = 'vtsls' }

  for _, server_name in ipairs(require('mason-lspconfig').get_installed_servers()) do
    if not replaced[server_name] then
      if servers[server_name] then
        vim.lsp.config(server_name, servers[server_name]())
      end

      vim.lsp.enable(server_name)
    end
  end
end

function config.conform()
  local runtime = require('core.runtime')

  local formatters_by_ft = {
    lua = { 'stylua' },
    go = { 'gofumpt' },
    sql = { 'sql_formatter' },
    just = { 'just' },
    bzl = { 'buildifier' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
  }

  -- ruff sorts the imports, then formats (mason installs it).
  formatters_by_ft.python = { 'ruff_organize_imports', 'ruff_format' }

  -- Add Node.js-dependent formatters
  if runtime.has_nodejs() then
    local prettier_fts = {
      'javascript',
      'javascriptreact',
      'typescript',
      'typescriptreact',
      'css',
      'scss',
      'html',
      'json',
      'jsonc',
      'yaml',
      'markdown',
      'graphql',
    }
    for _, ft in ipairs(prettier_fts) do
      formatters_by_ft[ft] = { 'prettierd' }
    end
  end

  -- Add Python-dependent formatters
  if runtime.has_python() then
    formatters_by_ft.htmldjango = formatters_by_ft.htmldjango or {}
    table.insert(formatters_by_ft.htmldjango, 'djlint')
    formatters_by_ft.jinja = { 'djlint' }
  end

  require('conform').setup({
    formatters_by_ft = formatters_by_ft,
    format_on_save = function(bufnr)
      local bufname = vim.api.nvim_buf_get_name(bufnr)
      for _, pattern in ipairs(format_exclude_patterns) do
        if string.find(bufname, pattern) then
          return
        end
      end
      return { timeout_ms = 3000, lsp_format = 'fallback' }
    end,
  })
end

function config.lint()
  local runtime = require('core.runtime')
  local lint = require('lint')

  lint.linters_by_ft = {
    lua = { 'selene' },
    go = { 'golangcilint' },
    dockerfile = { 'hadolint' },
    bzl = { 'buildifier' },
  }

  -- Add Python linters only if available
  if vim.fn.executable('mypy') == 1 then
    lint.linters_by_ft.python = lint.linters_by_ft.python or {}
    table.insert(lint.linters_by_ft.python, 'mypy')
  end
  if vim.fn.executable('pylint') == 1 then
    lint.linters_by_ft.python = lint.linters_by_ft.python or {}
    table.insert(lint.linters_by_ft.python, 'pylint')
  end

  -- GitHub Actions linting (only in .github/workflows)
  if vim.fn.executable('actionlint') == 1 then
    lint.linters_by_ft.ghaction = { 'actionlint' }
  end

  -- Python-dependent linters
  if runtime.has_python() then
    lint.linters_by_ft.htmldjango = { 'djlint' }
    lint.linters_by_ft.jinja = { 'djlint' }
  end

  -- Linters that require a project config file to run correctly
  local linter_config_markers = {
    selene = { 'selene.toml' },
    golangcilint = { '.golangci.yml', '.golangci.yaml', '.golangci.toml', '.golangci.json' },
  }

  vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost' }, {
    callback = function()
      local linters = lint._resolve_linter_by_ft(vim.bo.filetype)
      local filtered = {}
      for _, name in ipairs(linters) do
        local markers = linter_config_markers[name]
        if markers == nil or vim.fs.find(markers, { path = vim.fn.expand('%:p:h'), upward = true })[1] then
          table.insert(filtered, name)
        end
      end
      lint.try_lint(filtered)
    end,
  })
end

function config.cmp()
  require('blink.cmp').setup({
    -- 'default' (recommended) for mappings similar to built-in completions (C-y to accept)
    -- 'super-tab' for mappings similar to vscode (tab to accept)
    -- 'enter' for enter to accept 'none' for no mappings
    --
    -- All presets have the following mappings:
    -- C-space: Open menu or open docs if already open
    -- C-n/C-p or Up/Down: Select next/previous item
    -- C-e: Hide menu
    -- C-k: Toggle signature help (if signature.enabled = true)
    --
    -- See :h blink-cmp-config-keymap for defining your own keymap
    keymap = { preset = 'enter' },

    appearance = {
      -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
      -- Adjusts spacing to ensure icons are aligned
      nerd_font_variant = 'mono',
    },

    snippets = { preset = 'default' },

    completion = {
      menu = {
        draw = {
          -- We don't need label_description now because label and label_description are already
          -- combined together in label by colorful-menu.nvim.
          columns = { { 'kind_icon' }, { 'label', gap = 1 } },
          components = {
            label = {
              text = function(ctx)
                return require('colorful-menu').blink_components_text(ctx)
              end,
              highlight = function(ctx)
                return require('colorful-menu').blink_components_highlight(ctx)
              end,
            },
            kind_icon = {
              text = function(ctx)
                local icon = ctx.kind_icon
                if vim.tbl_contains({ 'Path' }, ctx.source_name) then
                  local dev_icon, _ = require('nvim-web-devicons').get_icon(ctx.label)
                  if dev_icon then
                    icon = dev_icon
                  end
                else
                  icon = require('lspkind').symbol_map[ctx.kind] or ''
                end

                return icon .. ctx.icon_gap
              end,
              -- Optionally, use the highlight groups from nvim-web-devicons
              -- You can also add the same function for `kind.highlight` if you want to
              -- keep the highlight groups in sync with the icons.
              highlight = function(ctx)
                local hl = ctx.kind_hl
                if vim.tbl_contains({ 'Path' }, ctx.source_name) then
                  local dev_icon, dev_hl = require('nvim-web-devicons').get_icon(ctx.label)
                  if dev_icon then
                    hl = dev_hl
                  end
                end
                return hl
              end,
            },
          },
        },
      },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 500,
      },
    },

    -- Default list of enabled providers defined so that you can extend it
    -- elsewhere in your config, without redefining it, due to `opts_extend`
    sources = {
      default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
      providers = {
        lazydev = {
          name = 'LazyDev',
          module = 'lazydev.integrations.blink',
          -- lazydev completions come first in lua files
          score_offset = 100,
        },
        snippets = {
          opts = {
            search_paths = { vim.fn.stdpath('config') .. '/snippets' },
            global_snippets = { 'all' },
            extended_filetypes = {
              yaml = { 'kubernetes' },
              python = { 'django' },
            },
          },
        },
      },
    },

    -- (Default) Rust fuzzy matcher for typo resistance and significantly better performance
    -- You may use a lua implementation instead by using `implementation = "lua"` or fallback to the lua implementation,
    -- when the Rust fuzzy matcher is not available, by using `implementation = "prefer_rust"`
    --
    -- See the fuzzy documentation for more information
    fuzzy = { implementation = 'prefer_rust_with_warning' },
  })
end

return config
