-- register all text objects with which-key
local function ai_whichkey()
  ---@type table<string, string>
  local spec = {
    [' '] = 'Whitespace',
    ['"'] = 'Balanced "',
    ["'"] = "Balanced '",
    ['`'] = 'Balanced `',
    ['('] = 'Balanced (',
    [')'] = 'Balanced ) including white-space',
    ['>'] = 'Balanced > including white-space',
    ['<lt>'] = 'Balanced <',
    [']'] = 'Balanced ] including white-space',
    ['['] = 'Balanced [',
    ['}'] = 'Balanced } including white-space',
    ['{'] = 'Balanced {',
    ['?'] = 'User Prompt',
    _ = 'Underscore',
    a = 'Argument',
    b = 'Balanced ), ], }',
    c = 'Class',
    d = 'Digit(s)',
    e = 'CamelCase / snake_case',
    f = 'Function',
    g = 'Entire file',
    i = 'Indent',
    o = 'Block, conditional, loop',
    q = 'Quote `, ", \'',
    t = 'Tag',
    u = 'Use/call function & method',
    U = 'Use/call without dot in name',
  }
  local m = {}

  local ai_opts = { a = 'Around', i = 'Inside' }
  local np_opts = { n = 'Next', L = 'Prev' }
  -- setup textobject
  for k, v in pairs(spec) do
    for ai in pairs(ai_opts) do
      local desc = (ai == 'i' and v) or v:gsub(' including.*', '')
      table.insert(m, { ai .. k, desc = desc })
      for np in pairs(np_opts) do
        table.insert(m, { ai .. np .. k, desc = desc })
      end
    end
  end

  -- setup groups
  for ai, ai_desc in pairs(ai_opts) do
    table.insert(m, { ai, group = ai_desc })
    for np, np_desc in pairs(np_opts) do
      table.insert(m, { ai .. np, group = np_desc })
    end
  end

  require('which-key').add({ mode = { 'o', 'x' }, m })
end

return {
  'nvim-mini/mini.nvim',
  version = false,
  config = function()
    -- mini.ai
    local extra = require('mini.extra')
    local ai = require('mini.ai')
    ai.setup({
      mappings = {
        -- around_next = 'aN',
        -- inside_next = 'iN',
        around_last = 'aL',
        inside_last = 'iL',
      },
      custom_textobjects = {
        c = ai.gen_spec.treesitter({ a = '@class.outer', i = '@class.inner' }),
        d = extra.gen_ai_spec.number(),
        -- d = extra.gen_ai_spec.diagnostic(),
        e = { -- Word with case
          { '%u[%l%d]+%f[^%l%d]', '%f[%S][%l%d]+%f[^%l%d]', '%f[%P][%l%d]+%f[^%l%d]', '^[%l%d]+%f[^%l%d]' },
          '^().*()$',
        },
        f = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),
        g = extra.gen_ai_spec.buffer(),
        -- `al` selects the entire buffer, `il` selects the current line
        l = (function()
          local buffer, line = extra.gen_ai_spec.buffer(), extra.gen_ai_spec.line()
          return function(ai_type, id, opts)
            if ai_type == 'a' then
              return buffer(ai_type, id, opts)
            end
            return line(ai_type, id, opts)
          end
        end)(),
        o = ai.gen_spec.treesitter({ -- code block
          a = { '@block.outer', '@conditional.outer', '@loop.outer' },
          i = { '@block.inner', '@conditional.inner', '@loop.inner' },
        }),
        t = { '<([%p%w]-)%f[^<%w][^<>]->.-</%1>', '^<.->().*()</[^/]->$' }, -- tags (regex from LazyVim)
        u = ai.gen_spec.function_call(), -- u for "Usage"
        U = ai.gen_spec.function_call({ name_pattern = '[%w_]' }), -- without dot in function name
      },
    })
    extra.setup()
    require('klungs.utils').on_load('which-key.nvim', function() vim.schedule(ai_whichkey) end)

    -- mini.indentscope
    -- TODO: consider creating custom textobject instead of using mini.indentscope or snacks.scope
    if true then
      require('mini.indentscope').setup({
        -- Disable drawing, only use for the textobject and jump functionality
        draw = {
          predicate = function() return false end,
        },
        options = {
          try_as_border = true,
        },
      })
    end

    -- mini.surround
    require('mini.surround').setup({
      mappings = {
        find = 's]',
        find_left = 's[',
      },
      custom_surroundings = {
        -- Swap the default behaviour of the brackets to make it more consistent with mini.ai brackets textobject.
        -- Opening bracket doesn't include padding and closing bracket include padding.
        ['('] = { output = { left = '(', right = ')' } },
        [')'] = { output = { left = '( ', right = ' )' } },
        ['['] = { output = { left = '[', right = ']' } },
        [']'] = { output = { left = '[ ', right = ' ]' } },
        ['{'] = { output = { left = '{', right = '}' } },
        ['}'] = { output = { left = '{ ', right = ' }' } },
        ['<'] = { output = { left = '<', right = '>' } },
        ['>'] = { output = { left = '< ', right = ' >' } },
      },
    })

    -- mini.icons
    require('mini.icons').setup({
      extension = {
        ['jai'] = { glyph = 'J' },
      },
    })

    -- mini.splitjoin
    require('mini.splitjoin').setup({
      mappings = {
        toggle = 'S',
      },
    })
  end,
}
