-- Modern, Lua-based markdown filetype configuration
-- Merges markdown.vim, markdown_folding.vim, and document_preview_bindings.vim

-- 1. Buffer-Local Options
vim.opt_local.expandtab = true
vim.opt_local.tabstop = 4
vim.opt_local.shiftwidth = 4
vim.opt_local.conceallevel = 2
vim.opt_local.foldlevel = 99

-- Enable unconstrained line lengths (soft wrapping) and visual wrap by default
vim.opt_local.textwidth = 0
vim.opt_local.wrap = true

-- Comment formatting
vim.opt_local.comments = "s:<!--,m:    ,e:-->"

-- Custom formatoptions adjustment for GHI (GitHub Issues templates)
if vim.fn.expand("%:t"):match("GHI_") then
  vim.opt_local.formatoptions:remove("t")
end

-- 2. Custom Section Toggling Function (ToggleSection)
local function toggle_section(level)
  local thisline = vim.fn.getline('.')
  local nextline = vim.fn.getline(vim.fn.line('.') + 1)
  local tline = vim.fn.line('.')

  if nextline:match("^=+$") then
    vim.cmd("normal! jdd")
  elseif nextline:match("^-+$") then
    vim.cmd("normal! jdd")
  elseif thisline:match("^### .* ###$") then
    vim.cmd("normal! 04x$3h4x")
  elseif thisline:match("^#### .* ####$") then
    vim.cmd("normal! 05x$4h5x")
  end

  vim.cmd("normal! " .. tline .. "G")
  
  local folded = false
  local foldline = tline - 1
  if vim.fn.foldclosed('.') > -1 then
    folded = true
    vim.cmd("normal! zO")
  end

  if level == 1 then
    vim.cmd("normal VypVr=")
  elseif level == 2 then
    vim.cmd("normal VypVr-")
  elseif level == 3 then
    vim.cmd("normal! I### \x1bA ###\x1b")
  elseif level == 4 then
    vim.cmd("normal! I#### \x1bA ####\x1b")
  end

  if folded then
    local curline = vim.fn.line('.')
    vim.cmd("normal! " .. foldline .. "G")
    vim.cmd("normal! za")
    vim.cmd("normal! " .. curline .. "G")
  end

  if vim.fn.line('.') == vim.fn.line('$') then
    vim.cmd("normal! o\x1b")
  end
end

-- 3. Folding (treesitter-based)
vim.opt_local.foldmethod = "expr"
vim.opt_local.foldexpr = "v:lua.vim.treesitter.foldexpr()"

-- 4. Keymaps
local function map(mode, lhs, rhs, desc)
  vim.keymap.set(mode, lhs, rhs, { buffer = true, silent = true, desc = desc })
end


-- Header toggling bindings
map("n", "<leader>1", function() toggle_section(1) end, "Set H1 Underline (=)")
map("i", "<leader>1", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-g>u", true, true, true), "n", true)
  toggle_section(1)
end, "Set H1 Underline (=)")

map("n", "<leader>2", function() toggle_section(2) end, "Set H2 Underline (-)")
map("i", "<leader>2", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-g>u", true, true, true), "n", true)
  toggle_section(2)
end, "Set H2 Underline (-)")

map("n", "<leader>3", function() toggle_section(3) end, "Set H3 (###)")
map("i", "<leader>3", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-g>u", true, true, true), "n", true)
  toggle_section(3)
end, "Set H3 (###)")

map("n", "<leader>4", function() toggle_section(4) end, "Set H4 (####)")
map("i", "<leader>4", function()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-g>u", true, true, true), "n", true)
  toggle_section(4)
end, "Set H4 (####)")

-- 5. Links: `gf` follows markdown/[[wiki]] links via marksman (LSP), and falls
-- back to the built-in `gf` everywhere else (e.g. on a bare file path).
local link_nodes = {
  inline_link = true, full_reference_link = true, collapsed_reference_link = true,
  shortcut_link = true, link_text = true, link_destination = true, link_label = true,
}
local function cursor_on_link()
  -- Make sure the inline-markdown injection for this line is parsed, otherwise
  -- get_node() only sees the block-level `inline` node.
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  pcall(function() vim.treesitter.get_parser(0):parse({ row, row + 1 }) end)
  local ok, node = pcall(vim.treesitter.get_node, { ignore_injections = false })
  while ok and node do
    if link_nodes[node:type()] then return true end
    node = node:parent()
  end
  return false
end

map("n", "gf", function()
  local has_marksman = #vim.lsp.get_clients({ bufnr = 0, name = "marksman" }) > 0
  if has_marksman and cursor_on_link() then
    vim.lsp.buf.definition()
  else
    vim.cmd("normal! gf")
  end
end, "Follow link (marksman) or file under cursor")

-- 6. Checkboxes: toggle `- [ ]` <-> `- [x]`; on a plain list item, add `[ ]`.
local function toggle_checkbox()
  local line = vim.api.nvim_get_current_line()
  local new
  if line:match("^%s*[-*+] %[ %]") or line:match("^%s*%d+[.)] %[ %]") then
    new = line:gsub("%[ %]", "[x]", 1)
  elseif line:match("^%s*[-*+] %[[xX]%]") or line:match("^%s*%d+[.)] %[[xX]%]") then
    new = line:gsub("%[[xX]%]", "[ ]", 1)
  else
    new = line:gsub("^(%s*[-*+] )", "%1[ ] ", 1)
    if new == line then
      new = line:gsub("^(%s*%d+[.)] )", "%1[ ] ", 1)
    end
  end
  if new ~= line then vim.api.nvim_set_current_line(new) end
end
map("n", "<leader>ch", toggle_checkbox, "Toggle checkbox")

-- 7. K: hover preview of the link under the cursor (marksman) in a floating
-- window. Press K again to enter it and scroll; move the cursor to close it.
-- Overrides the global K -> <Nop> for markdown buffers only.
map("n", "K", function()
  if #vim.lsp.get_clients({ bufnr = 0, name = "marksman" }) > 0 then
    vim.lsp.buf.hover({ border = "rounded", max_width = 80, max_height = 20 })
  end
end, "Preview link (marksman hover)")

-- 8. ,o: outline of this file's headings in Telescope (fuzzy-find and jump).
map("n", "<leader>o", function()
  if #vim.lsp.get_clients({ bufnr = 0, name = "marksman" }) > 0 then
    require("telescope.builtin").lsp_document_symbols({ prompt_title = "Headings" })
  else
    vim.notify("marksman isn't attached to this buffer", vim.log.levels.WARN)
  end
end, "Outline: headings in this file")
