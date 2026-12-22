local conf = require('modules.lang.config')

return {
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    cond = function()
      return require('core.runtime').has_treesitter_cli()
    end,
    config = conf.nvim_treesitter,
  },

  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    branch = 'main',
    lazy = false,
    dependencies = { 'nvim-treesitter' },
    cond = function()
      return require('core.runtime').has_treesitter_cli()
    end,
    config = conf.nvim_treesitter_textobjects,
  },

  {
    'towolf/vim-helm',
  },

  {
    'pearofducks/ansible-vim',
  },

  {
    'lervag/vimtex',
    ft = 'tex',
  },
}
