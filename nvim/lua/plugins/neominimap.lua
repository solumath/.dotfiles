return {
  {
    "Isrothy/neominimap.nvim",
    version = "v3.*.*",
    lazy = false,
    init = function()
      vim.g.neominimap = {
        auto_enable = false,
        layout = "float",
        float = {
          minimap_width = 20,
          window_border = "none",
        },
        click = {
          enabled = true, -- mouse click jumps in main window
          auto_switch_focus = false, -- never move focus into minimap
        },
        -- keep minimap out of keyboard/window navigation
        exclude_filetypes = { "help", "snacks_dashboard", "snacks_picker_list" },
      }
    end,
  },
}
