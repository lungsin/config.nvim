return {
  -- Using default keymaps
  {
    '19bischof/nvim-ansible-vault',
    -- Pinned: upstream f2516a8 ("cleanup augroup") deleted the `original_win`
    -- local from Popup.open but left its two uses in close_popup(), so every
    -- save/close path throws "Invalid 'win': Expected Lua number". Unpin once
    -- that is fixed upstream.
    commit = '979194300592964a1097851e275ac6c703504c47',
    config = function()
      -- Inline decrypt runs `ansible-vault view /dev/stdin`, but vim.system feeds
      -- stdin via a socket, which /dev/stdin can't open (ENXIO). Use `-` instead.
      local Core = require('ansible-vault.core')
      local decrypt = Core.decrypt_inline_content
      Core.decrypt_inline_content = function(...)
        local system = vim.system
        vim.system = function(cmd, ...)
          if cmd[2] == 'view' and cmd[3] == '/dev/stdin' then
            cmd[3] = '-'
          end
          return system(cmd, ...)
        end
        local ok, value, err = pcall(decrypt, ...)
        vim.system = system
        if not ok then
          error(value, 0)
        end
        return value, err
      end
    end,
  },

  -- Keymaps are configured in ftplugin/ansible.lua as recommended by the plugin README
  { 'mfussenegger/nvim-ansible' },
}
