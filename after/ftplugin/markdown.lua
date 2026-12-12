-- Runs AFTER Neovim's built-in ftplugin/markdown.vim, which would otherwise
-- overwrite 'formatlistpat'.

-- Wrapped list items hang-indent under the item's text instead of under the
-- bullet. 'breakindentopt' list:-1 indents by the width of whatever
-- 'formatlistpat' matches at the start of the line.
vim.opt_local.breakindentopt = "list:-1"

-- List markers: -, *, + or 1. / 1) followed by an optional task checkbox
-- ([ ], [x], [X]), so wrapped "- [ ] task" lines align under "task".
vim.opt_local.formatlistpat = [[^\s*\%([-*+]\|\d\+[.)]\)\s\+\%(\[[ xX]\]\s\+\)\=]]
