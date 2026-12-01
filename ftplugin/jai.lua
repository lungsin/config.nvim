-- Requires jails to be installed
--  See https://github.com/SogoCZE/Jails
vim.lsp.enable('jails')

vim.cmd('compiler jai')

vim.bo.commentstring = '// %s'

-- Jai stdlib (modules, how_to, examples)
local jai_path = vim.env.JAI_PATH or vim.fn.expand('~/jai/jai')

vim.keymap.set(
  'n',
  '<leader>fj',
  function() Snacks.picker.files({ cwd = jai_path, title = 'Find Jai' }) end,
  { buffer = true, desc = 'Find Jai Stdlib File' }
)
vim.keymap.set(
  'n',
  '<leader>sj',
  function() Snacks.picker.grep({ cwd = jai_path, title = 'Grep Jai' }) end,
  { buffer = true, desc = 'Grep Jai Stdlib' }
)
