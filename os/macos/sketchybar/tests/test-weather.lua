-- Prueba el clima y su panel con un pronóstico inventado, sin iniciar una barra
-- ni consultar Open-Meteo.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path
local bar = require("tests.fake_bar")
HELPERS_HOME = config_dir .. "/helpers/"
COLORS = setmetatable({}, { __index = function() return 0xffffffff end })
require("items.weather.weather")
local weather = bar.items.weather

local function forecast()
  local data = {
    current = { time = "2026-12-02T22:45", temperature_2m = 33.6, apparent_temperature = 35.2,
      relative_humidity_2m = 49, wind_speed_10m = 5.5, weather_code = 0, is_day = 0 },
    hourly = { temperature_2m = {}, precipitation_probability = {}, precipitation = {} },
    daily = { time = {}, weather_code = { 0, 1, 3, 48, 65, 82, 99 }, temperature_2m_max = {},
      temperature_2m_min = {}, precipitation_probability_max = {} },
  }
  for hour = 1, 168 do
    data.hourly.temperature_2m[hour] = 20 + hour % 24 / 2
    data.hourly.precipitation_probability[hour] = hour % 100
    data.hourly.precipitation[hour] = 0
  end
  for day = 1, 7 do
    data.daily.time[day] = "2026-12-0" .. day + 1
    data.daily.temperature_2m_max[day], data.daily.temperature_2m_min[day] = 30 + day, 20 + day
    data.daily.precipitation_probability_max[day] = 10 * day
  end
  return data
end
local function update(data, exit_code)
  bar.send("weather", "routine")
  bar.last_command().callback(data, exit_code)
end

-- Without data a click goes to the web, and it tries again in a minute, once.
update("", 6)
update("", 6)
assert(weather.state.label.string == "--°C")
assert(#bar.delays == 1 and bar.delays[1].seconds == 60)
bar.send("weather", "mouse.clicked", { BUTTON = "left" })
assert(bar.last_command().command:find("^open 'https://weather.com"))
bar.wait()
assert(bar.last_command().command:find("api.open-meteo.com", 1, true))

local data = forecast()
data.hourly.precipitation[23], data.hourly.precipitation[24] = 0.2, 1
data.hourly.precipitation[25] = 9
bar.last_command().callback(data, 0)
assert(weather.state.label.string == "34°C 1.2mm", weather.state.label.string)
assert(weather.state.icon.string == "\u{e32b}")

-- A failed update keeps the last data.
update("", 6)
assert(weather.state.label.string == "34°C 1.2mm")

local function drawing()
  local command = bar.last_command().command
  assert(not command:find("nan") and not command:find("inf"), command)
  return command
end
bar.send("weather", "mouse.clicked", { BUTTON = "left" })
assert(drawing():find("Bold %S+ Wednesday 2\n") and drawing():find("Max 31°  Min 21°  Rain 10%%\n"))
-- The hour of the last data, at 22:45 of 23 hours: 12 + 20 + 440 * 22.75 / 23.
assert(drawing():find("\nrect 467 %d+ 1 128 "))

-- The fifth day, without some of its data.
data.hourly.temperature_2m[24 * 4 + 1] = nil
data.hourly.precipitation_probability[24 * 4 + 2] = nil
data.daily.precipitation_probability_max[5] = nil
bar.send("weather.panel.strip", "mouse.clicked", { PERCENTAGE = "64" })
assert(drawing():find("Bold %S+ Sunday 6\n") and drawing():find("Rain 0%%\n"))
assert(not drawing():find("\nrect %d+ %d+ 1 128 "), "the line of now is only for today")
-- A click at the edges stays in the week.
bar.send("weather.panel.strip", "mouse.clicked", { PERCENTAGE = "100" })
assert(drawing():find("Bold %S+ Tuesday 8\n"))
bar.send("weather.panel.strip", "mouse.clicked", { PERCENTAGE = "0" })
assert(drawing():find("Bold %S+ Wednesday 2\n"))
print("ok - weather, retries and forecast")
