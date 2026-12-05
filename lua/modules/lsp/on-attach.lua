-- Buffer-local LSP keys. Neovim 0.12 already maps K, grn, gra, grr, gri, grt, grx, gO and
-- <C-s> (see `:h lsp-defaults`); only keys that differ from those defaults are here.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp_buf_conf', { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end

    local bufnr = event.buf
    local fzf = require('fzf-lua')

    local nmap = function(keys, func, desc)
      vim.keymap.set('n', keys, func, { silent = true, buffer = bufnr, desc = 'LSP: ' .. desc })
    end

    nmap('gD', vim.lsp.buf.declaration, '[g]oto [D]eclaration')
    nmap('gd', vim.lsp.buf.definition, '[g]oto [d]efinition')
    nmap('gi', vim.lsp.buf.implementation, '[g]oto [i]mplementation')
    -- show references in fzf-lua in place of the quickfix list.
    nmap('grr', fzf.lsp_references, '[g]oto [r]eferences')
    nmap('<C-k>', vim.lsp.buf.signature_help, 'signature documentation')
    nmap('<Leader>wa', vim.lsp.buf.add_workspace_folder, '[w]orkspace [a]dd Folder')
    nmap('<Leader>wr', vim.lsp.buf.remove_workspace_folder, '[w]orkspace [r]emove Folder')
    nmap('<Leader>wl', function()
      vim.print(vim.lsp.buf.list_workspace_folders())
    end, '[w]orkspace [l]ist Folders')
    nmap('<Leader>D', vim.lsp.buf.type_definition, 'Type [D]efinition')
    nmap('<Leader>rn', vim.lsp.buf.rename, '[r]e[n]ame')
    nmap('<Leader>ds', fzf.lsp_document_symbols, '[d]ocument [s]ymbols')
    nmap('<Leader>ws', fzf.lsp_live_workspace_symbols, '[w]orkspace [s]ymbols')
    nmap('<Leader>uh', function()
      vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }), { bufnr = bufnr })
    end, 'toggle inlay hint')
    nmap('gl', vim.diagnostic.open_float, 'Show diagnostic float')
    nmap('<Leader>lr', '<Cmd>lsp restart<CR>', '[l]sp [r]estart for current buffer')
    nmap('<Leader>lR', function()
      local names = vim.tbl_map(function(c)
        return c.name
      end, vim.lsp.get_clients())
      vim.cmd.lsp({ args = vim.list_extend({ 'restart' }, names) })
    end, '[l]sp [R]estart all clients')
    nmap('<Leader>li', '<Cmd>checkhealth vim.lsp<CR>', '[l]sp [i]nfo')
    vim.keymap.set({ 'n', 'x' }, '<Leader>ca', vim.lsp.buf.code_action, {
      buffer = bufnr,
      desc = 'LSP: [c]ode [a]ction',
    })

    if client:supports_method('textDocument/documentHighlight', bufnr) then
      local hl_group = vim.api.nvim_create_augroup('lsp_document_highlight_' .. bufnr, { clear = true })
      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        group = hl_group,
        buffer = bufnr,
        callback = vim.lsp.buf.document_highlight,
      })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        group = hl_group,
        buffer = bufnr,
        callback = vim.lsp.buf.clear_references,
      })
    end

    if client:supports_method('textDocument/codeLens', bufnr) then
      nmap('<Leader>la', vim.lsp.codelens.run, 'Run Code [L]ens [A]ction')
      vim.lsp.codelens.enable(true, { bufnr = bufnr })
    end
  end,
})
