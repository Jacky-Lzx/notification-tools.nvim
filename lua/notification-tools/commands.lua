local UserCommand = require("base_tools.user_command")
local M = {}
local owned = {}
local function create(name, callback, opts)
  require("notification-tools.user_command").create(name, callback, opts)
  owned[name] = vim.api.nvim_get_commands({})[name].definition
end

function M.clear()
  local current = vim.api.nvim_get_commands({})
  for name, definition in pairs(owned) do
    if current[name] and current[name].definition == definition then
      require("notification-tools.user_command").delete(name)
    end
  end
  owned = {}
end

function M.setup(tools)
  create("NotificationToolsInfo", function()
    tools.notify(
      vim.inspect(tools.status()),
      "info",
      { title = "notification-tools.nvim", filetype = "lua" }
    )
  end, { desc = "Inspect notification configuration, ownership and runtime state" })
  local function history_command(callback, description)
    return function(args)
      local opts = {}
      for _, arg in ipairs(args.fargs) do
        local key, value = arg:match("^(%a+)=(.+)$")
        assert(
          key == "level" or key == "source" or key == "title",
          "expected level=, source= or title="
        )
        opts[key] = value
      end
      callback(opts)
    end, {
      desc = description,
      force = true,
      nargs = "*",
      complete = function(lead)
        return UserCommand.match_candidates({ "level=", "source=", "title=" }, lead)
      end,
    }
  end
  local callback, opts = history_command(tools.show_history, "Notification history")
  create("Notifications", callback, opts)
  callback, opts = history_command(tools.pick_history, "Fuzzy search notification history")
  create("NotificationsPick", callback, opts)
  create("NotificationsDismiss", function()
    tools.dismiss()
  end, { desc = "Dismiss visible notifications", force = true })
  create(
    "NotificationsClear",
    tools.clear_history,
    { desc = "Clear notification history", force = true }
  )
  create("NotificationsLatest", function()
    if not tools.show_notification() then
      vim.api.nvim_echo({ { "No notifications" } }, false, {})
    end
  end, { desc = "Read the latest notification", force = true })
  create("NotificationsDnd", function(args)
    local value = args.args
    assert(
      value == "" or vim.tbl_contains({ "on", "off", "toggle" }, value),
      "expected on, off or toggle"
    )
    local enabled
    if value == "on" or value == "off" then
      enabled = tools.set_dnd(value == "on")
    else
      enabled = tools.toggle_dnd()
    end
    vim.api.nvim_echo({ { "Notifications DND: " .. (enabled and "on" or "off") } }, false, {})
  end, {
    nargs = "?",
    force = true,
    desc = "Toggle notification do not disturb",
    complete = function(lead)
      return UserCommand.match_candidates({ "on", "off", "toggle" }, lead)
    end,
  })
  create(
    "NotificationToolsDemo",
    tools.demo,
    { desc = "Preview notifications and tasks", force = true }
  )
end

return M
