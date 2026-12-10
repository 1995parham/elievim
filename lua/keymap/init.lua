-- editor and plugin key mappings. vim.keymap.set is non-recursive by default.
local map = vim.keymap.set

-- space is the leader key, so it does nothing on its own.
map({ 'n', 'x' }, ' ', '<Nop>')

-- blink.cmp owns <Tab> in insert mode.
pcall(vim.keymap.del, 'i', '<Tab>')

-- buffers
map('n', '<Leader>bk', '<Cmd>bdelete<CR>', { silent = true, desc = 'close buffer' })
map('n', '<Leader>bn', '<Cmd>bnext<CR>', { silent = true, desc = 'next buffer' })
map('n', '<Leader>bp', '<Cmd>bprevious<CR>', { silent = true, desc = 'previous buffer' })
map('n', '<Leader>bb', '<Cmd>FzfLua buffers<CR>', { silent = true, desc = 'buffer browser' })
map('n', '<Leader>qq', '<Cmd>%bwipeout! | Dashboard<CR>', { silent = true, desc = 'back to dashboard' })

-- tabs
map('n', '<C-w>n', '<Cmd>tabnext<CR>', { desc = 'next tab' })
map('n', '<C-w>p', '<Cmd>tabprevious<CR>', { desc = 'previous tab' })
map('n', '<C-w>c', '<Cmd>tabnew<CR>', { desc = 'new tab' })

-- dashboard
map('n', '<Leader>n', '<Cmd>DashboardNewFile<CR>', { silent = true, desc = 'new file' })
map('n', '<Leader>ss', '<Cmd>SessionSave<CR>', { silent = true, desc = 'save session' })
map('n', '<Leader>sl', '<Cmd>SessionLoad<CR>', { silent = true, desc = 'load session' })

-- built-in directory browser (`:h dir`) on the working directory
map('n', '<Leader>pff', '<Cmd>edit .<CR>', { silent = true, desc = 'browse working directory' })

-- fzf-lua
map('n', '<Leader>man', '<Cmd>FzfLua manpages<CR>', { silent = true, desc = 'man pages' })
map('n', '<Leader>fa', '<Cmd>FzfLua live_grep<CR>', { silent = true, desc = 'live grep' })
map('n', '<Leader>sf', '<Cmd>FzfLua files<CR>', { silent = true, desc = '[s]earch [f]iles' })
map('n', '<Leader>fu', vim.lsp.buf.references, { desc = '[f]ind [u]sage' })

-- do want to have a Panda in your neovim?
map('n', '<Leader>dd', function()
  require('duck').hatch('🐼')
end, { desc = 'hatch the [d]uck' })
map('n', '<Leader>dk', function()
  require('duck').cook()
end, { desc = 'coo[k] the [d]uck' })

-- toggleterm with its friends
map(
  'n',
  '<Leader>ot',
  '<Cmd>ToggleTerm dir=git_dir direction=horizontal size=35<CR>',
  { silent = true, desc = 'open/close horizontal terminal' }
)
map(
  'n',
  '<Leader>oo',
  '<Cmd>exe v:count1 . "ToggleTerm dir=git_dir direction=tab"<CR>',
  { silent = true, desc = 'open/close terminal in a new tab' }
)
map('n', '<Leader>odo', '<Cmd>LazyDockerToggle<CR>', { silent = true, desc = 'open/close lazydocker' })
map('n', '<Leader>oi', '<Cmd>IPythonToggle<CR>', { silent = true, desc = 'open/close ipython' })
map('n', '<Leader>odj', '<Cmd>DjangoShellPlusToggle<CR>', { silent = true, desc = 'open/close django shell_plus' })
map(
  'n',
  '<Leader>hc',
  '<Cmd>GitHistoryToggle<CR>',
  { silent = true, desc = 'show 5 last commit to help you write your commit message' }
)

map('t', '<Esc>', [[<C-\><C-n>]], { silent = true })

for i = 1, 9 do
  map(
    { 'n', 't' },
    string.format('<M-%d>', i),
    string.format('<Cmd>%dToggleTerm dir=git_dir direction=tab<CR>', i),
    { silent = true, desc = string.format('open/close terminal %d in a new tab', i) }
  )
end
map({ 'n', 't' }, '<M-0>', '<Cmd>ToggleTermToggleAll<CR>', { silent = true, desc = 'toggle all terminals at once' })
