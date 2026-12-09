return {
  'jake-stewart/multicursor.nvim',
  branch = '1.0',
  enabled = true,
  config = function()
    local mc = require('multicursor-nvim')
    mc.setup()

    local set = vim.keymap.set

    -- Add or skip cursor above/below the main cursor.
    set('n', '<S-up>', function() mc.lineAddCursor(-1) end)
    set('n', '<S-down>', function() mc.lineAddCursor(1) end)
    set('n', '<C-S-up>', function() mc.lineSkipCursor(-1) end)
    set('n', '<C-S-down>', function() mc.lineSkipCursor(1) end)

    -- Add or skip adding a new cursor by matching word/selection
    set({ 'n', 'x' }, '<C-n>', function() mc.matchAddCursor(1) end)
    set({ 'n', 'x' }, '<M-n>', function() mc.matchSkipCursor(1) end)
    set({ 'n', 'x' }, '<C-p>', function() mc.matchAddCursor(-1) end)
    set({ 'n', 'x' }, '<M-p>', function() mc.matchSkipCursor(-1) end)

    -- Add and remove cursors with control + left click.
    set('n', '<c-leftmouse>', mc.handleMouse)
    set('n', '<c-leftdrag>', mc.handleMouseDrag)
    set('n', '<c-leftrelease>', mc.handleMouseRelease)

    -- Disable and enable cursors.
    -- TODO: figure out a better keymap
    set({ 'n', 'x' }, '<leader>m', mc.toggleCursor, { desc = 'Toggle multicursor' })

    -- Jumplist support
    vim.keymap.set({ 'v', 'n' }, '<c-i>', mc.jumpForward)
    vim.keymap.set({ 'v', 'n' }, '<c-o>', mc.jumpBackward)

    -- Mappings defined in a keymap layer only apply when there are
    -- multiple cursors. This lets you have overlapping mappings.
    mc.addKeymapLayer(function(layerSet)
      -- Select a different cursor as the main one.
      layerSet({ 'n', 'x' }, '<S-left>', mc.prevCursor)
      layerSet({ 'n', 'x' }, '<S-right>', mc.nextCursor)

      -- Delete the main cursor.
      layerSet({ 'n', 'x' }, '<leader>x', mc.deleteCursor)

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
    set('n', '<leader>gv', mc.restoreCursors)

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
