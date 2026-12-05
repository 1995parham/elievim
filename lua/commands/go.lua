-- :GoDoc [symbol] shows `go doc` output in a float, or the LSP hover with no argument.
vim.api.nvim_create_user_command('GoDoc', function(opts)
  if #opts.fargs == 0 then
    return vim.lsp.buf.hover()
  end

  vim.system({ 'go', 'doc', unpack(opts.fargs) }, { text = true }, function(out)
    local lines = vim.split(vim.trim(out.stdout or ''), '\n')
    if out.code ~= 0 or lines[1] == '' then
      return
    end

    vim.schedule(function()
      vim.lsp.util.open_floating_preview(lines, 'go', {
        close_events = { 'CursorMoved', 'CursorMovedI', 'BufHidden', 'InsertCharPre' },
        focusable = true,
      })
    end)
  end)
end, { desc = 'go doc', nargs = '*' })
