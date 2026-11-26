local tools = require("notification-tools")
---@type notification_tools.Config
local opts = {
  notify = true,
  window = { padding = { horizontal = 2 } },
  progress = {
    style = "bar",
    history = "errors",
    spinner = { "." },
    display_delay = 180,
    error_ttl = 5000,
  },
  notification = {
    dnd_level = "ERROR",
    filter = function(notice)
      local source = notice.source:lower()
      return source == "background" and "history" or nil
    end,
  },
  lsp = { ignore = { "ignored" } },
  messages = { enabled = true, routes = { lua_print = "history", search_count = "drop" } },
}
---@type notification_tools.API
local api = tools.setup(opts)
local messages = api.attach_messages()
if messages then
  ---@type boolean
  local attached = messages:is_active()
  messages:detach()
  assert(attached)
end
local id = api.notify({ "message" }, "Warn", { title = "Build", timeout = 0 })
api.notify("updated", 3, { replace = id and { id = id } or nil, markdown = false })
api.notify("my-plugin.nvim: Updated", "info", { title = "my-plugin.nvim", body = "Updated" })
api.notify("{ enabled = true }", "info", { filetype = "lua" })
api.notify({ enabled = true }, "info", { filetype = "text" })
api.notify("Info: { enabled = true }", "info", {
  markdown = false,
  spans = { { start = 6, finish = 24, filetype = "lua" } },
})
local task = api.progress({ id = "consumer:one", percentage = 0, history = false })
---@type notification_tools.TaskHandle
local updated = task:update({ percentage = 65, message = "Working", history = "all" })
updated:finish("Done", "success")
task:cancel()
---@type boolean
local active = task:is_active()
---@type notification_tools.Record[]
local history = api.history({ level = "warning", source = "Build", title = "build" })
---@type notification_tools.TaskSnapshot[]
local tasks = api.tasks()
api.show_history({ level = 3 })
api.pick_history({ level = "warn", source = "compiler", title = "Build" })
api.show_notification(id)
api.dismiss(id)
api.set_dnd(true)
api.toggle_dnd()
api.is_dnd()
api.clear_tasks()
api.clear_history()
api.teardown()
return { history = history, tasks = tasks, active = active, id = updated.id }
