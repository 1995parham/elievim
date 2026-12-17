local cache_dir = vim.fn.expand('~/.cache/nvim/')

for _, dir in ipairs({ 'undo', 'view' }) do
  vim.fn.mkdir(cache_dir .. dir, 'p')
end

-- disable distribution plugins
vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_nvim_zip_plugin = 1
vim.g.loaded_matchit = 1
vim.g.loaded_matchparen = 1
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Use space as leader key
vim.g.mapleader = ' '

require('core.options')

-- Enable redesigned messages and commandline UI (ui2): removes
-- "Press ENTER" prompts and adds cmdline syntax highlighting.
-- See `:h ui2`.
local ok, ui2 = pcall(require, 'vim._core.ui2')
if ok then
  ui2.enable()
end

if vim.g.neovide then
  require('core.neovide')
end

local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim
    .system({
      'git',
      'clone',
      '--filter=blob:none',
      'https://github.com/folke/lazy.nvim.git',
      '--branch=stable', -- latest stable release
      lazypath,
    })
    :wait()
end
vim.opt.rtp:prepend(lazypath)

-- every lua/modules/<name>/plugins.lua is a lazy.nvim spec.
local specs = { { import = 'keymap.plugins' } }
for _, f in ipairs(vim.api.nvim_get_runtime_file('lua/modules/*/plugins.lua', true)) do
  specs[#specs + 1] = { import = f:match('lua/(.+)%.lua$'):gsub('/', '.') }
end
require('lazy').setup(specs, {
  -- plugins are fetched over ssh, and ssh shares one connection per host
  -- (ControlMaster) so one Touch ID covers them all; GitHub refuses more than
  -- about 10 sessions on one connection, so keep the parallel fetches below that
  concurrency = 8,
})

require('commands')
require('keymap')

-- Check runtime dependencies and notify user if something is missing
-- Use defer to avoid blocking startup
vim.defer_fn(function()
  require('core.runtime').notify_missing_runtimes()
end, 1000) -- Wait 1 second after startup

-- Create user command to check runtime status
vim.api.nvim_create_user_command('RuntimeStatus', function()
  require('core.runtime').print_summary()
end, { desc = 'Show runtime environment status (Node.js, Python, etc.)' })
