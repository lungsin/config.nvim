return {
  'jake-stewart/multicursor.nvim',
  branch = 'native',
  enabled = true,
  config = function()
    local mc = require('multicursor-nvim')
    mc.setup()

    local set = require('klungs.utils').keymap_set

    set({ 'n', 'x' }, 'q', '<Nop>')
    set({ 'n', 'x' }, '<leader>q', 'q', { remap = false, desc = 'Record macro' })

    -- Add cursor above/below the main cursor.
    set('n', '<S-up>', function() mc.lineAddCursor(-1) end, { desc = 'Cursors: add above' })
    set('n', '<S-down>', function() mc.lineAddCursor(1) end, { desc = 'Cursors: add below' })

    -- Add or skip adding a new cursor by matching word/selection
    set({ 'n', 'x' }, '<C-n>', function() mc.matchAddCursor(1) end, { desc = 'Cursors: add next match' })
    set({ 'n', 'x' }, '<C-S-n>', function() mc.matchSkipCursor(1) end, { desc = 'Cursors: skip next match' })
    set({ 'n', 'x' }, '<C-p>', function() mc.matchAddCursor(-1) end, { desc = 'Cursors: add prev match' })
    set({ 'n', 'x' }, '<C-S-p>', function() mc.matchSkipCursor(-1) end, { desc = 'Cursors: skip prev match' })

    -- Add and remove cursors with control + left click.
    set('n', '<c-leftmouse>', mc.handleMouse)
    set('n', '<c-leftdrag>', mc.handleMouseDrag)
    set('n', '<c-leftrelease>', mc.handleMouseRelease)

    -- Disable and enable cursors.
    set({ 'n', 'x' }, 'Q', mc.toggleCursor, { desc = 'Toggle multicursor' })

    -- Jumplist support
    set({ 'v', 'n' }, '<c-i>', mc.jumpForward)
    set({ 'v', 'n' }, '<c-o>', mc.jumpBackward)

    -- Mappings defined in a keymap layer only apply when there are
    -- multiple cursors. This lets you have overlapping mappings.
    mc.addKeymapLayer(function(layerSet)
      -- Select a different cursor as the main one.
      layerSet({ 'n', 'x' }, '<S-left>', mc.prevCursor, { desc = 'Cursors: jump prev' })
      layerSet({ 'n', 'x' }, '<S-right>', mc.nextCursor, { desc = 'Cursors: jump next' })

      -- Delete the main cursor.
      layerSet({ 'n', 'x' }, 'qd', mc.deleteCursor, { desc = 'Cursors: delete main cursor' })

      -- Enable and clear cursors using escape.
      layerSet('n', '<esc>', function()
        if not mc.cursorsEnabled() then
          mc.enableCursors()
        else
          mc.clearCursors()
        end
      end)
    end)

    -- bring back cursors if you accidentally clear them
    -- set('n', { 'qu' }, mc.restoreCursors, { desc = 'Cursors: restore' })
    set('n', 'qu', 'gQ', { desc = 'Cursors: restore' })

    -- toggle follow
    set('n', { 'qf', 'q=' }, 'q=', { desc = 'Cursors: toggle follow' })

    -- Pressing `<leader>miwap` will create a cursor in every match of the
    -- string captured by `iw` inside range `ap`.
    -- This action is highly customizable, see `:h multicursor-operator`.
    set({ 'n', 'x' }, 'qm', mc.operator, { desc = 'Cursors: match (op)(op)' })
    ---@diagnostic disable-next-line: missing-fields
    set(
      { 'n', 'x' },
      { 'gm', 'qw' },
      function() mc.operator({ motion = 'iw' }) end,
      { desc = 'Cursors: match word (op)' }
    )

    -- Align cursor columns.
    set('n', 'qa', mc.alignCursors, { desc = 'Cursors: align' })

    -- Customize how cursors look.
    local hl = vim.api.nvim_set_hl
    hl(0, 'MultiCursorCursor', { reverse = true })
    hl(0, 'MultiCursorVisual', { link = 'Visual' })
    hl(0, 'MultiCursorSign', { link = 'SignColumn' })
    hl(0, 'MultiCursorMatchPreview', { link = 'Search' })
    hl(0, 'MultiCursorDisabledCursor', { reverse = true })
    hl(0, 'MultiCursorDisabledVisual', { link = 'Visual' })
    hl(0, 'MultiCursorDisabledSign', { link = 'SignColumn' })
  end,
}
