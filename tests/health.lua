vim.opt.rtp:prepend(vim.fn.getcwd())
local reports = {}
for _, level in ipairs({ "start", "ok", "warn", "info", "error" }) do
  vim.health[level] = function(message)
    reports[#reports + 1] = { level, message }
  end
end
local health = require("notification-tools.health")
health.check()
local version_message = "base-tools.nvim " .. require("base_tools").version .. " is compatible."
assert(vim.deep_equal(reports[2], { "ok", version_message }), vim.inspect(reports))
assert(not package.loaded["notification-tools"], "Health must not initialize an unused renderer")
assert(#reports == 3 and reports[3][1] == "info")
package.loaded["notification-tools"] = {
  status = function()
    return { configured = true, config = { notify = true }, owns_notify = false }
  end,
}
reports = {}
health.check()
assert(
  reports[3][1] == "warn" and reports[3][2]:find("vim.notify was replaced", 1, true),
  vim.inspect(reports)
)
for _, row in ipairs(reports) do
  assert(
    row[2] ~= "Notification runtime requirements are satisfied.",
    "A broken renderer must not report all-clear"
  )
end
print("notification-tools.nvim: inactive inspection and actual renderer failure reporting passed")
