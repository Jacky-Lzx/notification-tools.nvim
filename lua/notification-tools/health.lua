local M = {}

local required_base_tools = "^0.1.16"

function M.check()
  vim.health.start("notification-tools.nvim")

  if vim.fn.has("nvim-0.12") == 0 then
    vim.health.error("Neovim 0.12+ is required", { "Upgrade Neovim" })
    return
  end

  local ok, base_tools = pcall(require, "base_tools")
  if not ok then
    vim.health.error("Could not load base-tools.nvim:\n" .. tostring(base_tools), {
      "Install base-tools.nvim " .. required_base_tools,
    })
    return
  end

  local version = type(base_tools) == "table" and base_tools.version
  if type(version) ~= "string" or not vim.version.range(required_base_tools):has(version) then
    local found = type(version) == "string" and version or "no version reported"
    vim.health.error(
      ("base-tools.nvim %s is required (found %s)"):format(required_base_tools, found),
      {
        "Install a compatible base-tools.nvim version",
      }
    )
    return
  end

  vim.health.ok("base-tools.nvim " .. version .. " is compatible.")

  local issues = {}
  local function problem(level, message, advice)
    issues[#issues + 1] = { level = level, message = message, advice = advice }
  end
  local plugin = package.loaded["notification-tools"]
  local status = plugin and plugin.status()
  if not status or not status.configured then
    vim.health.info("Not active; notification ownership checks skipped.")
    return
  end
  if status.config.notify and not status.owns_notify then
    problem(
      "warn",
      "vim.notify was replaced; notifications no longer use this renderer.",
      { "Restore the intended notification owner or disable notify in notification-tools" }
    )
  end
  local messages = package.loaded["notification-tools.messages"]
  local noice = package.loaded["noice.config"]
  local opts = noice and noice.options
  if messages and messages.active() and opts and (opts.messages or {}).enabled then
    problem(
      "warn",
      "Noice messages are enabled; native message consumers conflict.",
      { "Disable Noice messages while notification-tools owns native messages" }
    )
  end

  table.sort(issues, function(a, b)
    if a.level ~= b.level then
      return a.level == "error"
    end
    return a.message < b.message
  end)
  for _, issue in ipairs(issues) do
    vim.health[issue.level](issue.message, issue.advice)
  end
  if #issues == 0 then
    vim.health.ok("Notification runtime requirements are satisfied.")
  end
  vim.health.info("Details: :NotificationToolsInfo")
end

return M
