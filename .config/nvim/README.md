# metalelf0 nvim config

Have fun ;)

## Multicursor (native, Neovim 0.13+)

Implemented in `lua/user/multicursor_native.lua` (source: JakovFreund gist, see file header). Loaded from `init.lua`. The `multicursor.nvim` plugin is disabled (`enabled = false` in `lua/user/plugins/multicursor.lua`).

| Mode   | Key | Action                                                                                           |
|--------|-----|--------------------------------------------------------------------------------------------------|
| Normal | `s` | Ctrl+D style: add cursor on word under cursor and jump to its next whole-word match. Repeat to add more. |
| Visual | `s` | Ctrl+D style: add cursor for selection and select next exact match. Repeat to add more.          |
| Visual | `S` | Ctrl+Shift+L style: cursor on every match of the selection.                                      |
| Normal | `q=` | Skip a match (gist default).                                                                    |
| Normal | `<Esc><Esc>` | Clear search highlight (`:noh`).                                                       |

Behavior:
- Matching is exact: case-sensitive (ignores `ignorecase`), literal (no regex), multi-line selections supported.
- Cursors are placed with the native `zq` operator, so each cursor gets its own selection.
- `follow` is toggled off during the jump and on afterwards (`vim.bo.follow`). Requires Neovim 0.13 stable; the module returns early on older versions.
- Built-in `s` (substitute char) and visual `S` (substitute lines) are replaced while the module is loaded.

Conflicts removed:
- `flash.nvim` `s` and `S` mappings commented out in `lua/user/plugins/flash-nvim.lua` (clashed with native `s` / visual `S`). Flash has no jump/treesitter keys now; `r`, `R`, `<c-s>` remain.
- `multicursor.nvim` keys (`<c-n>`, `<c-s>`, `<c-q>`, `<left>`, `<right>`, `<leader>x`, `<leader>ca`, visual `S`/`I`/`A`/`M`, `<leader>t`/`<leader>T`, `<c-leftmouse>`) are inactive with the plugin disabled.
- `<Esc><Esc>` in `lua/user/keymaps.lua` no longer calls `multicursor-nvim`.
