# elievim

<p align="center">
<img alt="elievim: your editor, your rules. Two pandas sit close together at a desk with a big screen, and one of them holds a letter with a heart." src=".github/assets/banner.webp" width="100%">
</p>

[![ci](https://img.shields.io/github/actions/workflow/status/1995parham/elievim/ci.yml?branch=main&style=flat-square&logo=githubactions&logoColor=white&label=ci)](https://github.com/1995parham/elievim/actions/workflows/ci.yml)
[![Neovim 0.13 or newer](https://img.shields.io/badge/neovim-0.13%2B-57A143?style=flat-square&logo=neovim&logoColor=white)](https://neovim.io)
[![License: MIT](https://img.shields.io/badge/license-MIT-F472B6?style=flat-square)](LICENSE)

Elievim is the [Neovim](https://neovim.io) configuration that I use every day, mostly for Go, Python, Rust, TypeScript and the files around them. _Ellie_ is a pet form of Elahe, and it comes from [Elahe Dastan](https://github.com/elaheh-dastan).

- 🧠 **Language servers install themselves.** [Mason](https://github.com/mason-org/mason.nvim) gets the servers, formatters and linters for the languages you have.
- 💾 **Files are formatted when you save.**
- 🔎 **Find anything** with [fzf-lua](https://github.com/ibhagwan/fzf-lua): files, text, symbols, man pages.
- 🌿 **Git in the editor**: changes beside the lines, blame, diffs and history.
- 🖥️ **A terminal one key away**, also for lazydocker and IPython.
- 🎨 **Warm colours** from [naz](https://github.com/1995parham/naz.vim).
- 🐼 **A panda that walks over your code.** Press <kbd>Space</kbd> <kbd>d</kbd> <kbd>d</kbd>.

## Install

You need Neovim 0.13 or newer, git, [fzf](https://github.com/junegunn/fzf), and a [Nerd Font](https://www.nerdfonts.com) for the icons. Node.js, Python and the [tree-sitter CLI](https://github.com/tree-sitter/tree-sitter/tree/master/crates/cli) are optional. Without them some servers and the better colours are off, and elievim tells you which.

**1. Move your own configuration away**, if you have one:

```bash
mv ~/.config/nvim ~/.config/nvim.backup
mv ~/.local/share/nvim ~/.local/share/nvim.backup
```

**2. Get elievim and start it.** The first start installs the plugins.

```bash
git clone https://github.com/1995parham/elievim ~/.config/nvim
nvim
```

> [!TIP]
> To try it beside your own configuration, clone it to `~/.config/elievim` and start it with `NVIM_APPNAME=elievim nvim`. Your files stay as they are.

## Keys

The leader key is <kbd>Space</kbd>. Press it and wait a moment: [which-key](https://github.com/folke/which-key.nvim) shows what you can press next.

| Keys | What they do |
| --- | --- |
| `Space` `s` `f` | find a file |
| `Space` `f` `a` | find text in all files |
| `Space` `b` `b` | choose an open file |
| `Space` `o` `t` | open or close the terminal |
| `g` `d` | go to the definition |
| `g` `r` `r` | show where it is used |
| `K` | show the documentation |
| `Space` `r` `n` | rename |
| `Space` `c` `a` | code actions, such as filling a Go struct |
| `]` `c` and `[` `c` | next and previous git change |
| `Space` `h` `p` | show a git change |
| `g` `c` `c` | comment a line, or `g` `c` for a selection |

The rest are in [`lua/keymap/init.lua`](lua/keymap/init.lua) and [`lua/modules/lsp/on-attach.lua`](lua/modules/lsp/on-attach.lua). Useful commands are `:OverseerRun` to run a task in the background, `:GoDoc`, `:RuntimeStatus` and `:checkhealth vim.lsp`.

> [!NOTE]
> [hardtime.nvim](https://github.com/m4xshen/hardtime.nvim) is on. It stops you when you repeat keys such as `j` many times, so that you learn faster ways. `:Hardtime disable` turns it off.

## Make it yours

```text
init.lua
lua/
├── core/       start, options, and the check for Node.js, Python and tree-sitter
├── keymap/     the keys
├── commands/   your own commands, such as :GoDoc
└── modules/
    ├── lang/   Tree-sitter and file types
    ├── lsp/    language servers, completion, formatting, linting
    ├── tools/  search, git, tasks
    └── ui/     theme, dashboard, status line, terminal
after/ftdetect/ file types that Neovim doesn't know
snippets/       snippets for Go, Lua, shell and just
```

**Add a plugin** in the `plugins.lua` of the module it belongs to. Each one is a list for [lazy.nvim](https://lazy.folke.io/spec):

```lua
{
  'chentoast/marks.nvim',
  event = 'VeryLazy',
  opts = {},
},
```

Longer settings go in the `config.lua` beside it. A new folder in `modules` with a `plugins.lua` is found by itself.

**Add a language server** in two places: its Mason package in [`mason-packages.lua`](lua/modules/lsp/mason-packages.lua), and its settings, if it needs any, in [`servers.lua`](lua/modules/lsp/servers.lua).

**Add a key** in [`lua/keymap/init.lua`](lua/keymap/init.lua):

```lua
map('n', '<Leader>n', '<Cmd>DashboardNewFile<CR>', { silent = true, desc = 'new file' })
```

<details>
<summary><b>Faster key repeat</b></summary>

<br>

On macOS, then log out and in again:

```bash
defaults write NSGlobalDomain KeyRepeat -int 1
defaults write NSGlobalDomain InitialKeyRepeat -int 10
```

On Linux with X11:

```bash
xset r rate 210 40
```

</details>

## License

[MIT](LICENSE). The illustration in the banner was made with an image model.
