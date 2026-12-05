<h1 align="center">The Way of Life</h1>

<h6 align="center">Your editor, your rules</h6>

<p align="center">
  <img src="https://github.com/elaheh-dastan.png" alt="Elaheh"><br>
  <img src="https://img.shields.io/github/actions/workflow/status/1995parham/elievim/ci.yml?label=ci&logo=github&style=for-the-badge&branch=main" alt="GitHub Workflow Status">
  <img alt="GitHub" src="https://img.shields.io/github/license/1995parham/elievim?logo=gnu&style=for-the-badge">
</p>

# Introduction

Neovim is a modern and powerful text editor that is fully compatible with Vim and supports Lua plugins,
LSP client, and remote plugins. It is a project that seeks to aggressively refactor Vim in order to simplify maintenance,
enable advanced UIs, and maximize extensibility.
You can learn more about Neovim from its [official website](https://neovim.io/),
its [GitHub repository](https://github.com/neovim/neovim), or its [releases page](https://github.com/neovim/neovim/releases).

## Structure

```text
├── init.lua
├── 📂 lua
│   ├── 📂 core                    heart of elievim
│   │   ├── init.lua               bootstrap and lazy.nvim setup
│   │   ├── neovide.lua            neovide-specific configuration
│   │   ├── options.lua            vim options that differ from the defaults
│   │   └── runtime.lua            checks for node, python and tree-sitter
│   │
│   ├── 📂 keymap
│   │   ├── init.lua               key mappings
│   │   └── plugins.lua
│   │
│   ├── 📂 commands
│   │   ├── init.lua
│   │   └── go.lua
│   │
│   └── 📂 modules
│       ├── 📂 lang
│       │   ├── config.lua
│       │   └── plugins.lua
│       ├── 📂 lsp
│       │   ├── config.lua
│       │   └── plugins.lua
│       ├── 📂 tools
│       │   ├── config.lua
│       │   └── plugins.lua
│       └── 📂 ui
│           ├── config.lua
│           └── plugins.lua
├── 📂 after/ftdetect             filetype detection (vim.filetype.add)
└── 📂 snippets                   snippets
    ├── all.lua
    ├── go.lua
    ├── justfile.lua
    ├── lua.json
    ├── package.json
    └── sh.lua

```

## Nomenclature

_Ellie_ is a pet form of _Elahe_ coming from [Elahe Dastan](https://github.com/elahe-dastan/).

## How to Install?

You need to remove your old configuration and then install `elievim` using:

```bash
rm -Rf ~/.config/nvim
rm -Rf ~/.local/share/nvim
rm -Rf ~/.cache/nvim

git clone https://github.com/1995parham/elievim
```

## How to register plugins?

When you have a new module in the `modules` folder, you can register plugins as follows in the `plugins.lua`:

```lua
local conf = require('modules.ui.config')

return {
    {'1995parham/naz.vim', config = conf.naz},
    {'plugin github repo name'},
}
```

## What is `config`?

This is a keyword of [lazy.nvim](https://github.com/folke/lazy.nvim),
and you need to check its document.
If a plugin has many configs you can create other file in
`modules/your-folder-name/config.lua` and avoid making the `plugins.lua` file too long.

```lua
return {
    -- modules/completion/plugins.lua
    {
      'neovim/nvim-lspconfig',
      -- used filetype to lazy load lsp
      -- config your language filetype in here
      ft = { 'lua','rust','c','cpp'},
      config = conf.nvim_lsp,
    },

    -- modules/tools/plugins.lua
    {
      'nvim-telescope/telescope.nvim',
      -- use command to lazy load.
      cmd = 'Telescope',
      config = conf.telescope,
      dependencies = {
        { 'nvim-lua/popup.nvim' },
        { 'nvim-lua/plenary.nvim' },
        { 'nvim-telescope/telescope-fzy-native.nvim' },
      }
    },
}
```

## How to config key mapping?

Key mappings are in `keymap/init.lua` and use `vim.keymap.set` directly. It is non-recursive by default, so `noremap` is not necessary.

```lua
local map = vim.keymap.set

map('n', '<Leader>n', '<Cmd>DashboardNewFile<CR>', { silent = true, desc = 'new file' })
map({ 'n', 't' }, '<M-0>', '<Cmd>ToggleTermToggleAll<CR>', { desc = 'toggle all terminals at once' })
```

LSP mappings are buffer-local and are in `modules/lsp/on-attach.lua`. Neovim already maps `K`, `grn`, `gra`, `grr`, `gri`, `grt`, `grx` and `gO` (see `:h lsp-defaults`), so map only the keys that differ. Use `:lsp restart` and `:checkhealth vim.lsp` to restart and inspect the language servers.

Use `:h vim.keymap.set` to know more about.

## LSP Tools Requirements

To utilize Language Servers, you'll typically need the following commands:

```bash
- luarocks
- npm / node
- pip / python
```

### Configuration

Language servers are configured in `lua/modules/lsp/config.lua` based on
[`nvim-lspconfig`](https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md).

- Install Language Servers: Use [`mason.nvim`](https://github.com/williamboman/mason.nvim) to install
  the language servers you need.
- Automatic Configuration (Recommended): Most language servers will be automatically configured
  by [`mason-lspconfig.nvim`](https://github.com/williamboman/mason-lspconfig.nvim).
- Manual Configuration (Optional): If a server isn't automatically configured, or you prefer manual setup,
  add configurations to `lua/modules/lsp/config.lua`.

```lua
['taplo'] = function()
  require('lspconfig').taplo.setup({})
end,
```

If you use this approach, make sure you don't also manually set up servers
directly via `lspconfig` as this will cause servers to be set up more than
once.

## Tips

### Improve key repeat

```bash
# macOS (needs a restart)
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 10

# Linux (X11)
xset r rate 210 40
```

## Links

- <https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md>
- <https://github.com/neovim/nvim-lspconfig/wiki>
- <https://github.com/williamboman/mason.nvim/tree/main/lua/mason-registry>
- <https://github.com/jose-elias-alvarez/null-ls.nvim/blob/main/doc/MAIN.md>
- <https://neovim.io/doc/user/>
- <https://github.com/ray-x/go.nvim>

## Languages

This document outlines useful features of my development configuration
specifically designed for Python and Go projects.

### General

- Need to **comment out** a section of code while in virtual mode? This configuration offers a handy shortcut!
  Simply use the key combination `gc` while your selection is active.
  This will efficiently comment out all the lines within your chosen block.

- I am using [`oversser.nvim`](https://github.com/stevearc/overseer.nvim) to run commands in the background,
  these commands includes `npm run dev`, `npm start`, `just start`, etc.

- This configuration leverages the power of [`oversser.nvim`](https://github.com/stevearc/overseer.nvim) to seamlessly
  run background commands directly within Neovim. This eliminates the need to switch windows or terminals,
  keeping you focused on your coding flow.
  Overseer allows you to execute common development commands like `npm run dev`, `npm start`, and `just start`
  in the background. This means you can initiate development servers, linters, or other long-running processes
  without interrupting your work in Neovim.
  Activate Overseer with a simple keyboard shortcut: `spc + r + r`.
  This brings up the Overseer interface where you can choose the command you want to run in the background.
  Overseer takes care of the execution, freeing you to focus on your code.

### Golang

- I love the `FillStruct` feature included in this configuration!
  Here's how it works:

  1. Place your cursor inside a struct definition.
  2. Trigger the code actions menu using `spc + c + a` (or your preferred shortcut).
  3. Look for the Fill Struct action and select it.

  Voilà! Your struct will be populated with empty fields, ready for you to customize.
  The implementation details for this feature can be found in the `reftool.lua` file of the go.nvim plugin:
  <https://github.com/ray-x/go.nvim/blob/master/lua/go/reftool.lua>.
