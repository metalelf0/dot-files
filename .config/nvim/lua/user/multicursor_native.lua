-- Native multicursor (Neovim 0.13+), VSCode-style Ctrl+D / Ctrl+Shift+L.
-- Source: https://gist.github.com/JakovFreund/2216528e89ab2dbdfc1e786ea0a3b3d1
-- Loaded from init.lua. Replaces the multicursor.nvim plugin (disabled in lua/user/plugins/multicursor.lua).
--
-- KEYS
--   Normal  <C-n>   Ctrl+D on a word: place a cursor at the start of the word under the
--                   cursor and jump to its next whole-word match. Press again to add more.
--   Visual  <C-n>   Ctrl+D on a selection: add a cursor for the selection and select the
--                   next match of the exact selected text. Press again to add more.
--   Visual  g<C-n>  Ctrl+Shift+L: a cursor on every match of the selected text.
--
--   Normal  q=n     Skip a match.
--   Normal  <C-l>   Clear multicursors (Neovim 0.13 built-in).
--
-- `<C-n>` in normal/visual only shadows built-in `<C-n>` (redundant with `j`), leaving
-- `s`/`S` free for flash.nvim and insert-mode `<C-n>` completion untouched.
--
-- Matching is exact: case-sensitive (ignores 'ignorecase'), literal (no regex), and
-- selections spanning several lines work.

local keys = {
    next_word = '<C-n>', -- normal mode: add cursor, go to next match of word
    next_selection = '<C-n>', -- visual mode: add cursor, go to next match of selection
    all_selection = 'g<C-n>', -- visual mode: cursor on every match of selection
}

if vim.fn.has('nvim-0.13') == 0 then
    return
end

local mc_ns = vim.api.nvim_create_namespace('nvim.multicursor')

-- Move the primary cursor onto an extra cursor's position, removing that extra cursor
local function take_primary(lnum, col)
    vim.api.nvim_win_set_cursor(0, { lnum, col })
    for _, m in ipairs(vim.api.nvim_buf_get_extmarks(0, mc_ns, { lnum - 1, col }, { lnum - 1, col }, {})) do
        vim.api.nvim_buf_del_extmark(0, mc_ns, m[1])
    end
end

-- Normal <C-n>: add a cursor at the current word, jump to its next whole-word match.
vim.keymap.set('n', keys.next_word, function()
    local word = vim.fn.expand('<cword>')
    if word == '' then
        return
    end
    vim.bo.follow = false -- off during the jump, so only the primary moves
    local pos = vim.fn.searchpos([[\<]], 'bcn', vim.fn.line('.'))
    vim.api.nvim_buf_set_extmark(0, mc_ns, pos[1] - 1, pos[2] - 1, {})
    -- like `*`, but exact case regardless of 'ignorecase'
    vim.fn.setreg('/', [[\V\C\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]])
    vim.v.searchforward = 1
    vim.cmd('normal! n')
    -- wrapped around onto an existing cursor: the primary takes its place
    local r, c = unpack(vim.api.nvim_win_get_cursor(0))
    take_primary(r, c)
    vim.bo.follow = true
end, { desc = 'Multicursor: add cursor and go to next match' })

-- Set the search pattern to the exact selected text. Returns selection start, end, pattern.
local function select_pattern()
    local s, e = vim.fn.getpos('v'), vim.fn.getpos('.')
    if s[2] > e[2] or (s[2] == e[2] and s[3] > e[3]) then
        s, e = e, s
    end
    local text = vim.fn.getregion(s, e, { type = vim.fn.mode() })
    local escaped = vim.tbl_map(function(l)
        return vim.fn.escape(l, [[\]])
    end, text)
    vim.fn.setreg('/', [[\V\C]] .. table.concat(escaped, [[\n]]))
    vim.bo.follow = false
    return s, e, vim.fn.getreg('/')
end

-- add a cursor for the selection and select the next match.
-- Cursors are placed with the native `zq` operator (not the extmark API), because only
-- `zq` gives each cursor its own selection. Placing cursors through the API can't do that
-- yet (neovim/neovim#42258).
vim.keymap.set('x', keys.next_selection, function()
    local s, e, pat = select_pattern()
    vim.api.nvim_win_set_cursor(0, { e[2], e[3] - 1 })
    local m = vim.fn.searchpos(pat, 'W')
    if m[1] == 0 then -- no further match: keep the selection as it was
        vim.cmd('normal! \27gv')
        vim.bo.follow = true
        return
    end
    local me = vim.fn.searchpos(pat, 'cenW')
    -- run zq over the range from the first selection to the end of the new match
    vim.cmd('normal! \27')
    vim.api.nvim_buf_set_mark(0, '<', s[2], s[3] - 1, {})
    vim.api.nvim_buf_set_mark(0, '>', me[1], me[2] - 1, {})
    vim.cmd('normal! gvzqgn')
    take_primary(m[1], m[2] - 1)
    vim.cmd('normal! gn\27') -- the primary's own `gv` area is the new match
    vim.bo.follow = true
    -- Sent as if typed, so it repeats at every cursor and each one reselects its match.
    vim.api.nvim_feedkeys('gv', 'n', false)
end, { desc = 'Multicursor: add cursor and go to next match of selection' })

-- a cursor on every match of the selection.
vim.keymap.set('x', keys.all_selection, function()
    local s = select_pattern()
    vim.cmd('normal! \27')
    local view = vim.fn.winsaveview()
    vim.cmd('normal! ggVGzqgn')
    vim.fn.winrestview(view)
    take_primary(s[2], s[3] - 1)
    vim.cmd('normal! gn\27') -- the primary's own `gv` area is its match
    vim.bo.follow = true
    vim.api.nvim_feedkeys('gv', 'n', false) -- as if typed: selects the match at every cursor
end, { desc = 'Multicursor: add cursor at every match of selection' })
