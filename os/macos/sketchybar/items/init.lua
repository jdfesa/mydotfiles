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
}

for _, entry in ipairs(order) do
  if is_enabled(entry[1]) then
    safe_require(entry[2])
  end
end
