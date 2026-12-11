return {
  "bassamsdata/namu.nvim",
  cmd = "Namu",
  keys = {
    { "<leader>ss", "<cmd>Namu symbols<cr>", desc = "Search Symbols Namu", silent = true },
  },
  config = function()
    require("namu").setup({
      -- Enable the modules you want
      namu_symbols = {
        enable = true,
        ---@type NamuConfig
        options = {
          AllowKinds = {
            default = {
              "Function",
              "Method",
              "Class",
              "Module",
              "Property",
              "Variable",
              -- "Constant",
              -- "Enum",
              -- "Interface",
              -- "Field",
              -- "Struct",
            },
          },
        },
      },
    })
    -- vim.keymap.set("n", "<leader>th", ":Namu colorscheme<cr>", {
    --   desc = "Colorscheme Picker",
    --   silent = true,
    -- })
  end,
}
