--- Send a message to opencode, bypassing the picker.
--- If a sidekick-spawned opencode terminal is already attached, sends to it directly.
--- Otherwise, starts a new opencode terminal and sends after it's ready.
--- External opencode sessions (e.g. from tmux) are ignored.
local function send_opencode(msg)
  local State = require("sidekick.cli.state")
  local cli = require("sidekick.cli")
  -- Check if we already have a sidekick-spawned opencode terminal attached
  local attached = State.get({ name = "opencode", terminal = true, attached = true })
  if #attached > 0 then
    cli.send({ msg = msg, filter = { name = "opencode", terminal = true, attached = true } })
  else
    -- Get the unstarted opencode tool state
    local all = State.get({ name = "opencode" })
    -- Pick the first non-external one, or fallback to any
    local state
    for _, s in ipairs(all) do
      if not s.external then
        state = s
        break
      end
    end
    if not state then
      vim.notify("opencode not found", vim.log.levels.ERROR)
      return
    end
    -- Attach (this starts the terminal), then send
    local result = State.attach(state, { show = true, focus = false })
    vim.schedule(function()
      local rendered = cli.render({ msg = msg })
      if rendered and rendered ~= "" and result.session then
        result.session:send(rendered .. "\n")
      end
    end)
  end
end

return {
  -- Copilot is turned off on purpose: its language server used ~700 MB per nvim. The
  -- ai.copilot and ai.sidekick LazyVim extras are removed and copilot-language-server is
  -- uninstalled from mason (mason auto-starts every installed server). Without it, next
  -- edit suggestions (<tab> below) are inactive; only the opencode CLI integration is used.
  "folke/sidekick.nvim",
  enabled = false,
  opts = {
    cli = {
      tools = {
        opencode = {},
      },
    },
  },
  keys = {
    {
      "<tab>",
      function()
        if not require("sidekick").nes_jump_or_apply() then
          return "<Tab>"
        end
      end,
      expr = true,
      desc = "Goto/Apply Next Edit Suggestion",
    },
    {
      "<c-.>",
      function() require("sidekick.cli").focus() end,
      desc = "Sidekick Focus",
      mode = { "n", "t", "i", "x" },
    },
    { "<leader>aa", false },
    { "<leader>as", false },
    { "<leader>ad", false },
    { "<leader>at", false, mode = { "x", "n" } },
    { "<leader>af", false },
    { "<leader>av", false, mode = { "x" } },
    { "<leader>ap", false, mode = { "n", "x" } },
  },
}
