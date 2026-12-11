return {
  "Wansmer/treesj",
  dependencies = { "nvim-treesitter/nvim-treesitter" }, -- if you install parsers with `nvim-treesitter`
  keys = {
    {
      "<leader>j",
      function()
        require("treesj").toggle()
      end,
      desc = "Toggle Treesj Split/Join",
    },
  },
  config = function()
    require("treesj").setup({
      use_default_keymaps = false,
      max_join_length = 320,
    })
  end,
}
