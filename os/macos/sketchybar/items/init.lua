local function safe_require(path)
  local ok, err = pcall(require, path)
  if not ok then
    print("⚠️ Failed to load " .. path .. ": " .. err)
  end
end

local function is_enabled(mod)
  return MODULES[mod] and MODULES[mod].enable ~= false
end

-- Load order is bar order: left items from the left edge, right items from the
-- right edge.
local order = {
  { "logo", "items.logo.apple" },
  { "menus", "items.menus.menus" },
  { "spaces", "items.spaces.spaces" },
  { "front_app", "items.front_app.front_app" },
  { "microphone", "items.microphone.microphone" },
  { "network_speed", "items.network_speed.network_speed" },
  { "countdown", "items.countdown.countdown" },

  { "clock", "items.clock.clock" },
  { "weather", "items.weather.weather" },
  { "status", "items.status.status" },
  { "meters", "items.meters.meters" },
  { "log_warning", "items.log_warning.log_warning" },

  -- Previous layout, off in settings.lua.
  { "calendar", "items.calendar.calendar" },
  { "battery", "items.battery.battery" },
  { "wifi", "items.monitor.wifi" },
  { "volume", "items.volume.volume" },
  { "chat", "items.chat.qq_wechat" },
  { "brew", "items.brew.brew" },
  { "toggle_stats", "items.toggle_stats.toggle_stats" },
  { "cpu", "items.monitor.cpu" },
  { "mem", "items.monitor.mem" },
  { "netspeed", "items.monitor.netspeed" },
  { "music", "items.music.music" },
}

for _, entry in ipairs(order) do
  if is_enabled(entry[1]) then
    safe_require(entry[2])
  end
end
