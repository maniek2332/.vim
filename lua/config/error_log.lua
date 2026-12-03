-- Persist every error shown in Neovim to `stdpath("log")/error.log`, so it
-- can be inspected after the message is gone from the screen.
--
-- Two stages:
--   * Startup, before noice loads - vim.notify is wrapped so ERROR-level
--     notifications (e.g. lazy.nvim plugin config errors) are logged.
--   * Once noice loads (VeryLazy), it owns both vim.notify and the message
--     area, and refuses a wrapped vim.notify (checkhealth error). Instead,
--     `noice_route()` hooks into its routing: error notifications and error
--     messages (emsg, echoerr, lua_error, rpc_error - Vimscript errors, errors
--     in Lua callbacks/autocmds, RPC errors) are logged there.
--     Non-notify errors raised before VeryLazy are therefore not logged.
--
-- `:ErrorLog` opens the log file.

local M = {}

M.path = vim.fn.stdpath("log") .. "/error.log"

local ERROR_KINDS = {
  emsg = true,
  echoerr = true,
  lua_error = true,
  rpc_error = true,
}

local function write(source, text)
  local file = io.open(M.path, "a")
  if not file then return end
  file:write(("[%s] %s\n%s\n\n"):format(os.date("%Y-%m-%d %H:%M:%S"), source, text))
  file:close()
end

local function notify_source(opts)
  local title = type(opts) == "table" and opts.title
  return title and ("notify: " .. title) or "notify"
end

--- Route for noice's `routes` config. It never matches (so display is not
--- affected), its filter is only used to observe every routed message.
M.noice_route = function()
  -- noice may re-route an updated message object; log each one only once
  local logged = setmetatable({}, { __mode = "k" })

  return {
    filter = {
      cond = function(message)
        if logged[message] then return false end
        if message.event == "notify" and message.level == "error" then
          write(notify_source(message.opts), message:content())
        elseif message.event == "msg_show" and ERROR_KINDS[message.kind] then
          write(message.kind, message:content())
        else
          return false
        end
        logged[message] = true
        return false
      end,
    },
    opts = { skip = true },
  }
end

M.setup = function()
  -- Startup only: noice replaces vim.notify (dropping this wrapper) on load.
  local notify = vim.notify
  vim.notify = function(msg, level, opts)
    if level ~= nil and level >= vim.log.levels.ERROR then
      write(notify_source(opts), tostring(msg))
    end
    return notify(msg, level, opts)
  end

  vim.api.nvim_create_user_command("ErrorLog", function()
    vim.cmd.edit(vim.fn.fnameescape(M.path))
  end, { desc = "Open the error log" })
end

return M
