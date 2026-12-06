local home = assert(os.getenv("HOME"))
local config_dir = os.getenv("CONFIG_DIR") or home .. "/.config/sketchybar"
local state_path = home .. "/Library/Application Support/sketchybar-log-warning.state"

local function cached_status()
  local file = io.open(state_path, "r")
  if not file then return false, false end
  local header = file:read("*l") or ""
  file:close()
  local day, remaining, warning = header:match("^(%d%d%d%d%-%d%d%-%d%d) (%d+) ([01])$")
  return warning == "1", day == os.date("%Y-%m-%d") and remaining == "0"
end

local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

local visible = cached_status()
local badge = SBAR.add("item", "log_warning", {
  position = "right",
  drawing = visible,
  updates = true, -- The global when_shown default would stop checks when hidden.
  update_freq = 12 * 60 * 60,
  icon = { drawing = false },
  label = { string = "Log Warning", color = COLORS.base, padding_left = 8, padding_right = 8 },
  background = { drawing = true, color = COLORS.red, height = 22, corner_radius = 6, border_width = 0 },
})

local running = false
local command = "/usr/bin/python3 " .. shell_quote(config_dir .. "/items/log_warning/check-logs.py")
  .. " " .. shell_quote(state_path) .. " 2>/dev/null"

local function refresh()
  local _, limit_reached = cached_status()
  if running or limit_reached then return end
  running = true
  SBAR.exec(command, function(result, exit_code)
    running = false
    if exit_code ~= 0 or type(result) ~= "string" then return end
    local status = result:match("^(%a+)%s*$")
    if status == "on" or status == "off" then
      badge:set({ drawing = status == "on" })
    end
  end)
end

badge:subscribe("routine", refresh)
refresh()
