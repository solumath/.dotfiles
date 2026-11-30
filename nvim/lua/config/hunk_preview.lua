-- Click a gutter change sign: removed lines show as virtual lines (changed words highlighted),
-- code stays visible and editable. Click again to hide. Touching hunks are shown together.
local M = {}
local ns = vim.api.nvim_create_namespace("hunk_preview")

local DEL, DEL_WORD, ADD_WORD = "GitSignsDeleteVirtLn", "GitSignsDeleteVirtLnInLine", "GitSignsAddLnInline"

-- Words / whitespace / single chars, with 0-based byte ranges
local function tokens(s)
  local t, i = {}, 1
  while i <= #s do
    local w = s:match("^[%w_\128-\255]+", i) or s:match("^%s+", i) or s:sub(i, i)
    t[#t + 1] = { w, i - 1, i - 1 + #w }
    i = i + #w
  end
  return t
end

local function lines_of(t)
  return table.concat(vim.tbl_map(function(x) return x[1] end, t), "\n") .. "\n"
end

-- Differing byte ranges {start, end} in old and new line
local function word_diff(old, new)
  local a, b, res = tokens(old), tokens(new), { old = {}, new = {} }
  for _, d in ipairs(vim.diff(lines_of(a), lines_of(b), { result_type = "indices" })) do
    if d[2] > 0 then table.insert(res.old, { a[d[1]][2], a[d[1] + d[2] - 1][3] }) end
    if d[4] > 0 then table.insert(res.new, { b[d[3]][2], b[d[3] + d[4] - 1][3] }) end
  end
  return res
end

-- Virtual line chunks for a removed line, changed words highlighted stronger
local function virt_line(text, ranges, tabstop)
  local chunks, pos = {}, 0
  local function add(to, hl)
    if to > pos then
      chunks[#chunks + 1] = { text:sub(pos + 1, to):gsub("\t", (" "):rep(tabstop)), hl }
      pos = to
    end
  end
  for _, r in ipairs(ranges or {}) do
    add(r[1], DEL)
    add(r[2], DEL_WORD)
  end
  add(#text, DEL)
  return #chunks > 0 and chunks or { { "", DEL } }
end

-- Lines where a hunk's sign sits. Deletion: line above, or "topdelete" on the line below.
local function span(h)
  local s, c = h.added.start, h.added.count
  if c > 0 then return s, s + c - 1 end
  return math.max(s, 1), s == 0 and 1 or s + 1
end

-- Hunk at `line` plus neighbours with touching signs
local function group(buf, line)
  local hunks = require("gitsigns").get_hunks(buf) or {}
  table.sort(hunks, function(a, b) return a.added.start < b.added.start end)
  local function touch(a, b) return (span(b)) <= select(2, span(a)) + 1 end
  for i, h in ipairs(hunks) do
    local lo, hi = span(h)
    if line >= lo and line <= hi then
      local from, to = i, i
      while from > 1 and touch(hunks[from - 1], hunks[from]) do from = from - 1 end
      while to < #hunks and touch(hunks[to], hunks[to + 1]) do to = to + 1 end
      return vim.list_slice(hunks, from, to)
    end
  end
  return {}
end

local function render(buf, h)
  local s, tabstop = h.added.start, vim.bo[buf].tabstop
  local virt = {}
  for i, text in ipairs(h.removed.lines) do
    local d = h.added.lines[i] and word_diff(text, h.added.lines[i])
    for _, r in ipairs(d and d.new or {}) do
      vim.api.nvim_buf_set_extmark(buf, ns, s + i - 2, r[1], { end_col = r[2], hl_group = ADD_WORD })
    end
    virt[i] = virt_line(text, d and d.old, tabstop)
  end
  vim.api.nvim_buf_set_extmark(buf, ns, math.max(s - 1, 0), 0, {
    virt_lines = virt,
    virt_lines_above = h.added.count > 0 or s == 0,
  })
end

function M.toggle(buf, line)
  local hunks = vim.tbl_filter(function(h) return #h.removed.lines > 0 end, group(buf, line))
  if #hunks == 0 then return end
  local lo, hi = span(hunks[1]), 0
  for _, h in ipairs(hunks) do
    lo, hi = math.min(lo, (span(h))), math.max(hi, select(2, span(h)))
  end
  local shown = vim.api.nvim_buf_get_extmarks(buf, ns, { lo - 1, 0 }, { hi - 1, -1 }, {})
  if #shown == 0 then
    vim.tbl_map(function(h) render(buf, h) end, hunks)
  else
    vim.tbl_map(function(m) vim.api.nvim_buf_del_extmark(buf, ns, m[1]) end, shown)
  end
end

-- <LeftMouse> (n, x, i): toggle when clicking the gutter of a normal buffer, else plain click
function M.on_click()
  local pos = vim.fn.getmousepos()
  local win = pos.winid
  local buf = win ~= 0 and vim.api.nvim_win_get_buf(win)
  if buf and vim.bo[buf].buftype == "" and pos.wincol <= vim.fn.getwininfo(win)[1].textoff then
    -- keep an active selection / insert position untouched, only move the cursor in normal mode
    if vim.fn.mode() == "n" then
      vim.api.nvim_set_current_win(win)
      vim.api.nvim_win_set_cursor(win, { pos.line, 0 })
    end
    return M.toggle(buf, pos.line)
  end
  vim.api.nvim_feedkeys(vim.keycode("<LeftMouse>"), "n", false)
end

return M
