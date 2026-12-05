-- Only values that differ from the Neovim defaults live here (see `:h vim-differences`).
local cache_dir = vim.fn.expand('~/.cache/nvim/')

-- Neovim detects true colour itself, but the detection can fail through ssh and tmux.
vim.o.termguicolors = true

-- enable mouse support in normal and visual mode.
vim.o.mouse = 'nv'
vim.o.errorbells = true
vim.o.visualbell = true
vim.o.fileformats = 'unix,mac,dos'
vim.o.virtualedit = 'block'
vim.o.viewoptions = 'folds,cursor,curdir,slash,unix'
vim.o.sessionoptions = 'curdir,help,tabpages,winsize'
vim.o.clipboard = 'unnamedplus'
vim.o.wildignorecase = true
vim.o.wildignore = '.git,.hg,.svn,*.pyc,*.o,*.out,*.jpg,*.jpeg,*.png,*.gif,*.zip'
  .. ',**/tmp/**,*.DS_Store,**/node_modules/**,**/bower_modules/**'

vim.o.writebackup = false
vim.o.swapfile = false
vim.o.undofile = true
vim.o.undodir = cache_dir .. 'undo/'
vim.o.viewdir = cache_dir .. 'view/'
vim.o.spellfile = cache_dir .. 'spell/en.utf-8.add'
vim.o.shada = "!,'300,<50,@100,s10,h"

vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 10
vim.o.updatetime = 250
vim.o.redrawtime = 1500

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.infercase = true
vim.o.complete = '.,w,b,k'
vim.o.completeopt = 'menu,menuone,noselect'
vim.o.grepformat = '%f:%l:%c:%m'
vim.o.grepprg = 'rg --hidden --vimgrep --smart-case --'

vim.o.whichwrap = 'h,l,<,>,[,],~'
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.switchbuf = 'useopen'
vim.o.jumpoptions = 'stack'
-- keep the 0.12 defaults (linematch, inline:char, ...) and add ours on top.
vim.opt.diffopt:append({ 'iwhite', 'algorithm:patience' })

vim.o.showmode = false
vim.o.showcmd = false
vim.o.ruler = false
vim.o.shortmess = 'aoOTIcF'
vim.o.laststatus = 3
vim.o.showtabline = 2
vim.o.scrolloff = 2
vim.o.sidescrolloff = 5
vim.o.winwidth = 30
vim.o.winminwidth = 10
vim.o.equalalways = false
vim.o.helpheight = 12
vim.o.previewheight = 12
vim.o.cmdwinheight = 5
vim.o.pumheight = 15
vim.o.pumblend = 10
vim.o.winblend = 10
vim.o.winborder = 'rounded'

vim.o.list = true
vim.o.listchars = 'tab:  ,nbsp:+,trail:·,extends:→,precedes:←'
vim.o.showbreak = '↳  '
vim.o.breakat = [[\ \	;:,!?]]
vim.o.breakindentopt = 'shift:2,min:20'
vim.o.wrap = false
vim.o.linebreak = true
vim.o.number = true
vim.o.signcolumn = 'yes'
vim.o.colorcolumn = '120'
vim.o.synmaxcol = 2500

vim.o.formatoptions = '1jcroql'
vim.o.textwidth = 120
vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = -1
vim.o.shiftround = true

vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
-- an empty foldtext shows the folded line with its own highlights.
vim.o.foldtext = ''
vim.o.foldenable = false
vim.o.foldlevelstart = 99

vim.o.shell = vim.fn.executable('fish') == 1 and 'fish' or 'bash'
