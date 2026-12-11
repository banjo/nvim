return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- add tsx and treesitter
      vim.list_extend(opts.ensure_installed, {
        "http",
        "diff",
      })

      opts.indent = {
        enable = true,
        disable = { "javascript", "typescript" },
      }
    end,
  },
  {
    "aaronik/treewalker.nvim",
    enabled = false,
    cmd = "Treewalker",
    opts = {
      highlight = true, -- Whether to briefly highlight the node after jumping to it
      highlight_duration = 250, -- How long should above highlight last (in ms)
    },
  },
}
