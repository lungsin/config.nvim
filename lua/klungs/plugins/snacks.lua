---@module "snacks"
---@module "lazy"

local function is_fish_shell() return vim.o.shell:match('fish') ~= nil end

-- Library directories (stdlib, dependencies) for the current buffer, set by ftplugins.
local function library_dirs()
  local dirs = vim.b.library_dirs
  if not dirs or #dirs == 0 then
    Snacks.notify.warn('No library_dirs for filetype: ' .. vim.bo.filetype)
    return
  end
  return dirs
end

-- The following is the `nvim-remote` preset from lazygit config, with `--remote-tab` replaced with
-- `--remote`, and the `--remote-send "q"` (quits lazygit) replaced with hiding the snacks float.
local function get_lazygit_os_config()
  local hide = 'nvim --server "$NVIM" --remote-send "<Cmd>lua Snacks.lazygit()<CR>"'

  if is_fish_shell() then
    return {
      edit = 'begin; if test -z "$NVIM"; nvim -- {{filename}}; else; '
        .. hide
        .. '; nvim --server "$NVIM" --remote {{filename}}; end; end',
      editAtLine = 'begin; if test -z "$NVIM"; nvim +{{line}} -- {{filename}}; else; '
        .. hide
        .. '; nvim --server "$NVIM" --remote {{filename}}; nvim --server "$NVIM" --remote-send ":{{line}}<CR>"; end; end',
      editAtLineAndWait = 'nvim +{{line}} {{filename}}',
      openDirInEditor = 'begin; if test -z "$NVIM"; nvim -- {{dir}}; else; '
        .. hide
        .. '; nvim --server "$NVIM" --remote {{dir}}; end; end',
    }
  end
  return {
    edit = '[ -z "$NVIM" ] && (nvim -- {{filename}}) || ('
      .. hide
      .. ' && nvim --server "$NVIM" --remote {{filename}})',
    editAtLine = '[ -z "$NVIM" ] && (nvim +{{line}} -- {{filename}}) || ('
      .. hide
      .. ' &&  nvim --server "$NVIM" --remote {{filename}} && nvim --server "$NVIM" --remote-send ":{{line}}<CR>")',
    editAtLineAndWait = 'nvim +{{line}} {{filename}}',
    openDirInEditor = '[ -z "$NVIM" ] && (nvim -- {{dir}}) || ('
      .. hide
      .. ' && nvim --server "$NVIM" --remote {{dir}})',
  }
end

---@type LazySpec
return {
  'folke/snacks.nvim',
  priority = 1000,
  lazy = false,
  enabled = true,
  dependencies = {
    'nvim-mini/mini.nvim',
  },
  ---@type snacks.Config
  opts = {
    bigfile = { enabled = true },
    indent = {
      enabled = true,
      animate = { enabled = false },
      scope = { only_current = true },
    },
    scope = {
      -- Add textobject for indent, and keymaps for jump ]i and [i
      -- Custom keymaps similar to mini.ai jump
      -- TODO: consider creating custom indent textobjext instead of depending on snacks.scope or mini.indentscope
      enabled = false,
      keys = {
        jump = {
          ['gli'] = {
            min_size = 1, -- allow single line scopes
            bottom = false,
            cursor = false,
            edge = true,
            treesitter = { blocks = { enabled = false } },
            desc = 'jump to top edge of scope',
          },
          ['gni'] = {
            min_size = 1, -- allow single line scopes
            bottom = true,
            cursor = false,
            edge = true,
            treesitter = { blocks = { enabled = false } },
            desc = 'jump to bottom edge of scope',
          },
        },
      },
    },
    image = { enabled = true },
    input = { enabled = true },
    notifier = {
      enabled = true,
      timeout = 3000,
    },
    picker = {
      -- Enabled to override vim.ui.select
      enabled = true,
      matcher = { frecency = true },
    },
    explorer = {
      enabled = true,
    },
    quickfile = { enabled = true },
    terminal = { enabled = true },
    words = { enabled = true },
    zen = {
      toggles = { dim = false },
      win = {
        width = 120,
        col = 0, -- left-aligned instead of centered
        -- Opaque backdrop matching Normal bg (blend = 100 would disable the backdrop entirely)
        backdrop = { transparent = false, blend = 99 },
      },
    },
    styles = {
      notification = {
        -- wo = { wrap = true }, -- Wrap notifications
      },
      notification_history = {
        keys = {
          ['<ESC>'] = 'close',
          ['<C-c>'] = 'close',
        },
      },
    },
    lazygit = {
      enabled = true,
      config = {
        os = get_lazygit_os_config(),
      },
    },
  },
  keys = {
    -- Top Pickers & Explorer
    { '<leader><space>', function() Snacks.picker.smart() end, desc = 'Smart Find Files' },
    { '<leader>.', function() Snacks.picker.resume() end, desc = 'Resume' },
    { '<leader>,', function() Snacks.picker.buffers() end, desc = 'Buffers' },
    -- Handled by fff.nvim
    -- { '<leader>/', function() Snacks.picker.grep() end, desc = 'Grep' },
    { '<leader>:', function() Snacks.picker.command_history() end, desc = 'Command History' },
    { '<leader>n', function() Snacks.picker.notifications() end, desc = 'Notification History' },
    { '<leader>e', function() Snacks.explorer() end, desc = 'File Explorer' },
    -- find
    -- { '<leader>fc', function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end, desc = 'Find Config File' },
    -- { '<leader>ff', function() Snacks.picker.files() end, desc = 'Find Files' },
    -- {
    --   '<leader>fo',
    --   function()
    --     Snacks.picker.files({
    --       title = 'Oil ',
    --       confirm = function(picker, item)
    --         picker:close()
    --         if not item then
    --           return
    --         end
    --         local file_path = Snacks.picker.util.path(item) or item.file
    --         if not file_path then
    --           return
    --         end
    --         local dir_path = file_path:match('^(.*)[/\\][^/\\]*$')
    --         require('oil').toggle_float(dir_path)
    --       end,
    --     })
    --   end,
    --   desc = 'Find directory (Oil)',
    -- },
    { '<leader>fb', function() Snacks.picker.buffers({ sort_lastused = true }) end, desc = 'Buffers' },
    { '<leader>fg', function() Snacks.picker.git_files() end, desc = 'Find Git Files' },
    { '<leader>fp', function() Snacks.picker.projects() end, desc = 'Projects' },
    { '<leader>fr', function() Snacks.picker.recent() end, desc = 'Recent' },
    { '<leader>fu', function() Snacks.picker.buffers({ modified = true }) end, desc = 'Unsaved Buffers' },
    -- library (stdlib / dependencies), dirs set per filetype via `vim.b.library_dirs`
    {
      '<leader>fl',
      function()
        local dirs = library_dirs()
        if dirs then Snacks.picker.files({ dirs = dirs, title = 'Find Library' }) end
      end,
      desc = 'Find Library File',
    },
    {
      '<leader>sl',
      function()
        local dirs = library_dirs()
        if dirs then Snacks.picker.grep({ dirs = dirs, title = 'Grep Library' }) end
      end,
      desc = 'Grep Library',
    },
    -- grep
    { '<leader>sb', function() Snacks.picker.lines() end, desc = 'Current Buffer Lines' },
    { '<leader>sB', function() Snacks.picker.grep_buffers() end, desc = 'Grep Open Buffers' },
    { '<leader>sg', function() Snacks.picker.grep() end, desc = 'Grep' },
    { '<leader>sw', function() Snacks.picker.grep_word() end, desc = 'Grep cword', mode = { 'n', 'x' } },
    -- search
    { '<leader>s"', function() Snacks.picker.registers() end, desc = 'Registers' },
    { '<leader>s/', function() Snacks.picker.search_history() end, desc = 'Search History' },
    { '<leader>sa', function() Snacks.picker.autocmds() end, desc = 'Autocmds' },
    { '<leader>sb', function() Snacks.picker.lines() end, desc = 'Buffer Lines' },
    { '<leader>sc', function() Snacks.picker.command_history() end, desc = 'Command History' },
    { '<leader>sC', function() Snacks.picker.commands() end, desc = 'Commands' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = 'Diagnostics' },
    { '<leader>sD', function() Snacks.picker.diagnostics_buffer() end, desc = 'Buffer Diagnostics' },
    { '<leader>sh', function() Snacks.picker.help() end, desc = 'Help Pages' },
    { '<leader>sH', function() Snacks.picker.highlights() end, desc = 'Highlights' },
    { '<leader>si', function() Snacks.picker.icons() end, desc = 'Icons' },
    { '<leader>sj', function() Snacks.picker.jumps() end, desc = 'Jumps' },
    { '<leader>sk', function() Snacks.picker.keymaps() end, desc = 'Keymaps' },
    -- { '<leader>sl', function() Snacks.picker.loclist() end, desc = 'Location List' },
    { '<leader>sm', function() Snacks.picker.marks() end, desc = 'Marks' },
    { '<leader>sM', function() Snacks.picker.man() end, desc = 'Man Pages' },
    { '<leader>sp', function() Snacks.picker.lazy() end, desc = 'Search for Plugin Spec' },
    { '<leader>sq', function() Snacks.picker.qflist() end, desc = 'Quickfix List' },
    { '<leader>su', function() Snacks.picker.undo() end, desc = 'Undo History' },
    { '<leader>uC', function() Snacks.picker.colorschemes() end, desc = 'Colorschemes' },
    -- LSP / Diagnostics
    { 'gd', function() Snacks.picker.lsp_definitions() end, desc = 'Goto Definition' },
    { 'gD', function() Snacks.picker.lsp_declarations() end, desc = 'Goto Declaration' },
    { 'grr', function() Snacks.picker.lsp_references() end, nowait = true, desc = 'References' },
    { 'gri', function() Snacks.picker.lsp_implementations() end, desc = 'Goto Implementation' },
    { 'grt', function() Snacks.picker.lsp_type_definitions() end, desc = 'Goto Type Definition' },
    { 'gy', function() Snacks.picker.lsp_type_definitions() end, desc = 'Goto Type Definition' },
    { 'gai', function() Snacks.picker.lsp_incoming_calls() end, desc = 'C[a]lls Incoming' },
    { 'gao', function() Snacks.picker.lsp_outgoing_calls() end, desc = 'C[a]lls Outgoing' },
    { '<leader>ss', function() Snacks.picker.lsp_symbols() end, desc = 'LSP Symbols' },
    { '<leader>sS', function() Snacks.picker.lsp_workspace_symbols() end, desc = 'LSP Workspace Symbols' },
    -- Git
    { '<leader>gb', function() Snacks.picker.git_branches() end, desc = 'Git Branches' },
    { '<leader>gl', function() Snacks.picker.git_log() end, desc = 'Git Log' },
    { '<leader>gL', function() Snacks.picker.git_log_line() end, desc = 'Git Log Line' },
    { '<leader>gf', function() Snacks.picker.git_log_file() end, desc = 'Git Log File' },
    { '<leader>gs', function() Snacks.picker.git_status() end, desc = 'Git Status' },
    { '<leader>gS', function() Snacks.picker.git_stash() end, desc = 'Git Stash' },
    { '<leader>gd', function() Snacks.picker.git_diff() end, desc = 'Git Diff (Hunks)' },
    { '<leader>gx', function() Snacks.gitbrowse() end, desc = 'Git Browse', mode = { 'n', 'v' } },
    { '<leader>gq', function() Snacks.git.blame_line() end, desc = 'Git blame line', mode = { 'n', 'v' } },
    { '<leader>gg', function() Snacks.lazygit() end, desc = 'Lazygit', mode = 'n' },
    { '<c-s-g>', function() Snacks.lazygit() end, desc = 'Lazygit', mode = { 'n', 't' } },
    -- Other
    { '<leader>unh', function() Snacks.notifier.show_history() end, desc = 'Notification History' },
    { '<leader>und', function() Snacks.notifier.hide() end, desc = 'Dismiss All Notifications' },
    { '<leader>z', function() Snacks.zen() end, desc = 'Toggle Zen Mode' },
    { '<leader>Z', function() Snacks.zen.zoom() end, desc = 'Toggle Zoom' },
    --
    -- { '<leader>.', function() Snacks.scratch() end, desc = 'Toggle Scratch Buffer' },
    -- { '<leader>S', function() Snacks.scratch.select() end, desc = 'Select Scratch Buffer' },
    { '<leader>bd', function() Snacks.bufdelete() end, desc = 'Delete Buffer with preserved layout' },
    { '<leader>bo', function() Snacks.bufdelete.other() end, desc = 'Delete Other Buffer' },
    { '<leader>bi', function() Snacks.bufdelete.invisible() end, desc = 'Delete Invisible Buffer' },
    { '<leader>bu', function() Snacks.picker.buffers({ modified = true }) end, desc = 'Unsaved Buffers' },
    { '<leader>bD', '<cmd>bd<cr>', desc = 'Delete buffer and window' },
    { '<leader>bb', '<cmd>e #<cr>', desc = 'Switch to Other Buffer' },
    { '<leader>`', '<cmd>e #<cr>', desc = 'Switch to Other Buffer' },
    --
    -- { '<c-/>', function() Snacks.terminal() end, desc = 'Toggle Terminal', mode = { 'n', 't' } },
    -- { '<c-_>', function() Snacks.terminal() end, desc = 'which_key_ignore', mode = { 'n', 't' } },
  },
}
