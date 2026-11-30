return {
  {
    "lewis6991/gitsigns.nvim",
    keys = {
      {
        "<LeftMouse>",
        mode = { "n", "x", "i" },
        function()
          require("config.hunk_preview").on_click()
        end,
        desc = "Click gutter: toggle inline hunk preview",
      },
    },
  },
}
