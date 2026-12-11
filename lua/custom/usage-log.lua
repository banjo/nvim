-- Logs which keymaps, commands and lazy-loaded plugins are used, to find plugins that can be removed.
-- One tab-separated line per use in stdpath("state")/usage.log. :UsageReport shows the counts.
local log_path = vim.fs.joinpath(vim.fn.stdpath("state"), "usage.log")
local modes = { "n", "x", "i", "o" }
local wrappers = {}

local function log(kind, name, detail)
  local file = io.open(log_path, "a")
  if not file then
    return
  end
  file:write(table.concat({ os.date("%Y-%m-%d %H:%M"), kind, name, detail or "" }, "\t"), "\n")
  file:close()
end

local function source_of(callback)
  local source = debug.getinfo(callback, "S").source
  return source:match("/lazy/([^/]+)/") or source:match("/nvim/lua/(.+)%.lua$") or ""
end

local function wrap(map, buffer)
  if map.expr == 1 or map.lhs:find("^<Plug>") or map.lhs:find("^<SNR>") then
    return
  end
  local key = map.mode .. "\0" .. (buffer or 0) .. "\0" .. map.lhs
  if map.callback and map.callback == wrappers[key] then
    return
  end

  local run
  local source = ""
  if map.callback then
    run = map.callback
    source = source_of(map.callback)
  elseif map.rhs and map.rhs:lower():find("^<cmd>") then
    local keys = vim.api.nvim_replace_termcodes(map.rhs, true, true, true)
    run = function()
      vim.api.nvim_feedkeys(keys, "n", false)
    end
  else
    return
  end

  local label = map.mode .. " " .. vim.fn.keytrans(map.lhs)
  local detail = (map.desc or map.rhs or "") .. (source ~= "" and " [" .. source .. "]" or "")
  local wrapper = function(...)
    log("map", label, detail)
    return run(...)
  end
  wrappers[key] = wrapper

  vim.keymap.set(map.mode, map.lhs, wrapper, {
    buffer = buffer,
    desc = map.desc,
    silent = map.silent == 1,
    nowait = map.nowait == 1,
    noremap = map.noremap == 1,
  })
end

local function wrap_all(buffer)
  for _, mode in ipairs(modes) do
    local maps = buffer and vim.api.nvim_buf_get_keymap(buffer, mode) or vim.api.nvim_get_keymap(mode)
    for _, map in ipairs(maps) do
      pcall(wrap, map, buffer)
    end
  end
end

local group = vim.api.nvim_create_augroup("usage_log", { clear = true })
-- Plugins loaded during startup say nothing about usage, so only log loads after it.
local started = false

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "VeryLazy",
  callback = function()
    vim.defer_fn(function()
      started = true
      wrap_all()
    end, 200)
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "LazyLoad",
  callback = function(event)
    if started then
      log("load", event.data)
    end
    vim.defer_fn(wrap_all, 200)
  end,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    vim.defer_fn(function()
      if vim.api.nvim_buf_is_valid(event.buf) then
        wrap_all(event.buf)
      end
    end, 500)
  end,
})

vim.api.nvim_create_autocmd("CmdlineLeave", {
  group = group,
  callback = function()
    if vim.fn.getcmdtype() ~= ":" or vim.v.event.abort then
      return
    end
    local command = vim.fn.getcmdline():match("^[%s:]*'?<?,?'?>?%s*([%a][%w_!]*)")
    if command then
      log("cmd", command)
    end
  end,
})

vim.api.nvim_create_user_command("UsageReport", function()
  local counts = {}
  for line in io.lines(log_path) do
    local _, kind, name, detail = unpack(vim.split(line, "\t"))
    local id = kind .. "\t" .. name .. "\t" .. (detail or "")
    counts[id] = (counts[id] or 0) + 1
  end
  local rows = {}
  for id, count in pairs(counts) do
    table.insert(rows, { count, id })
  end
  table.sort(rows, function(a, b)
    return a[1] > b[1]
  end)
  local lines = {}
  for _, row in ipairs(rows) do
    table.insert(lines, string.format("%5d  %s", row[1], row[2]))
  end
  vim.cmd("new")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.bo.buftype = "nofile"
  vim.bo.bufhidden = "wipe"
end, { desc = "Show keymap, command and plugin usage counts" })
