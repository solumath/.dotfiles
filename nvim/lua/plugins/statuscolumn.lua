return {
  {
    "folke/snacks.nvim",
    opts = {
      statuscolumn = {
        -- no fold markers (folding unused), keep git signs
        right = { "git" },
      },
    },
    init = function()
      -- snacks wraps the whole statuscolumn in a click handler that runs `za`; disable it
      vim.api.nvim_create_autocmd("User", {
        pattern = "VeryLazy",
        callback = function()
          require("snacks.statuscolumn").click_fold = function() end
        end,
      })
    end,
  },
}
