-- ansible-ls works only on the yaml.ansible filetype.
vim.filetype.add({
  pattern = {
    ['.*/[^/]*playbook[^/]*/.*%.ya?ml'] = 'yaml.ansible',
    ['.*/[^/]*ansible[^/]*/.*%.ya?ml'] = 'yaml.ansible',
  },
})
