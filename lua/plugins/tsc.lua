return {
  "dmmulroy/tsc.nvim",
  cmd = "TSC",
  config = function()
    require("tsc").setup()
  end,
  dependencies = {
    -- Optional: for better notifications
    -- "rcarriga/nvim-notify",
    -- Optional: for Trouble integration
    "folke/trouble.nvim",
  },
}
