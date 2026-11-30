return {
  "saghen/blink.cmp",
  opts = {
    completion = {
      ghost_text = { enabled = true },
    },
    keymap = {
      -- Esc: close menu, else normal fallback
      ["<Esc>"] = { "cancel", "fallback" },
      -- Tab: accept menu item / snippet jump / indent line
      ["<Tab>"] = {
        "select_and_accept",
        "snippet_forward",
        -- indent whole line from any cursor pos
        function()
          vim.api.nvim_feedkeys(vim.keycode("<C-t>"), "n", false)
          return true
        end,
      },
      -- Shift-Tab: snippet back, else dedent whole line from any cursor pos
      ["<S-Tab>"] = {
        "snippet_backward",
        function()
          vim.api.nvim_feedkeys(vim.keycode("<C-d>"), "n", false)
          return true
        end,
      },
    },
  },
}
