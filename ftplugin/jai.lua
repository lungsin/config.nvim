-- Requires jails to be installed
--  See https://github.com/SogoCZE/Jails
vim.lsp.enable('jails')

vim.cmd('compiler jai')

vim.bo.commentstring = '// %s'

-- Jai stdlib (modules, how_to, examples), used by <leader>fl / <leader>sl
vim.b.library_dirs = { vim.env.JAI_PATH or vim.fn.expand('~/jai/jai') }
