return {
  "otavioschwanck/arrow.nvim",
  enabled = false,
  event = "VeryLazy",
  dependencies = {
    -- { "nvim-tree/nvim-web-devicons" },
    -- or if using `mini.icons`
    { "nvim-mini/mini.icons" },
  },
  opts = {
    show_icons = true,
    leader_key = "<leader>h", -- Recommended to be a single key
    buffer_leader_key = "m", -- Per Buffer Mappings
  },
}
