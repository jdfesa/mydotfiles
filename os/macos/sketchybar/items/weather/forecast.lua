-- The weather now, the temperature and chance of rain through a day, and the
-- week, like the panel of the Debian bar (WeatherPanel.qml). Click on a day: its
-- hours.
local PANEL = require("helpers.panel")

local WIDTH = 480
-- The chart, with room for the labels of its first and last hours and above.
local SIDE, HEADROOM, CHART = 20, 22, 128
local CHART_WIDTH = WIDTH - 2 * SIDE
local DAY = WIDTH / 7

local M = {}

--- Name and glyph of a weather code of the WMO.
function M.sky(code, day)
  if code == 0 then
    return { name = "Clear", icon = day and "\u{f185}" or "\u{e32b}" }
  elseif code <= 2 then
    return { name = "Partly cloudy", icon = day and "\u{e30c}" or "\u{e37e}" }
  elseif code == 3 then
    return { name = "Cloudy", icon = "\u{f0c2}" }
  elseif code <= 48 then
    return { name = "Fog", icon = "\u{e313}" }
  elseif code <= 57 then
    return { name = "Drizzle", icon = "\u{e308}" }
  elseif code <= 67 then
    return { name = "Rain", icon = "\u{e318}" }
  elseif code <= 77 or code == 85 or code == 86 then
    return { name = "Snow", icon = "\u{f0598}" }
  elseif code <= 82 then
    return { name = "Showers", icon = "\u{e316}" }
  end
  return { name = "Thunderstorm", icon = "\u{f0593}" }
end

local function degrees(value)
  return string.format("%.0f°", value or 0)
end

-- "2026-12-23" as "Wednesday 23" or "Wed".
local function date(text, format)
  local year, month, day = text:match("(%d+)-(%d+)-(%d+)")
  return (os.date(format, os.time({ year = year, month = month, day = day, hour = 12 })):gsub(" 0", " "))
end

local function hour_x(hour)
  return SIDE + CHART_WIDTH * hour / 23
end

local Forecast = {}
Forecast.__index = Forecast

local function paint_now(panel, now)
  local sky = M.sky(now.weather_code, now.is_day == 1)
  panel:text(0, sky.icon, COLORS.yellow, { size = 34 })
  panel:text(54, string.format("%.0f°C", now.temperature_2m), COLORS.text, { size = 24, bold = true, y = 5 })
  local x = 132
  panel:text(x, sky.name, COLORS.text, { size = 13, bold = true, y = 3 })
  panel:text(x, "Feels like " .. degrees(now.apparent_temperature), COLORS.dim, { y = 21 })
  panel:text(WIDTH, string.format("Humidity %.0f%%", now.relative_humidity_2m), COLORS.text, { align = "r", y = 3 })
  panel:text(WIDTH, string.format("Wind %.0f km/h", now.wind_speed_10m), COLORS.text, { align = "r", y = 21 })
  panel:next(40)
end

-- The temperature hour by hour from 00:00 to 23:00, with the hour of the last
-- data for today, and below it the highest chance of rain of each three hours.
local function paint_hours(panel, hourly, day, now)
  local first = 24 * day
  local temperatures, low, high = {}, math.huge, -math.huge
  for i = 1, 24 do
    temperatures[i] = hourly.temperature_2m[first + i] or temperatures[i - 1] or 0
    low, high = math.min(low, temperatures[i]), math.max(high, temperatures[i])
  end
  -- One degree more, or the peak loses half of its line.
  low, high = low - 2, high + 1
  local values = {}
  for i, value in ipairs(temperatures) do
    values[i] = (value - low) / (high - low)
  end
  panel:curve(SIDE, HEADROOM, CHART_WIDTH, CHART, COLORS.yellow, values)
  if day == 0 then
    local hour, minute = now.time:match("T(%d+):(%d+)")
    panel:rect(hour_x(math.min(23, hour + minute / 60)), HEADROOM, 1, CHART, COLORS.text)
  end
  for i = 1, 24, 3 do
    -- The curve half an hour away, where the label ends, can be higher.
    local peak = math.max(values[i], (values[i] + (values[i - 1] or values[i])) / 2, (values[i] + values[i + 1]) / 2)
    panel:text(hour_x(i - 1), degrees(temperatures[i]), COLORS.text,
      { align = "c", bold = true, y = HEADROOM + CHART * (1 - peak) - PANEL.LINE - 3 })
  end
  panel:next(HEADROOM + CHART)

  for i = 1, 24, 3 do
    local rain = 0
    for hour = first + i, first + i + 2 do
      rain = math.max(rain, hourly.precipitation_probability[hour] or 0)
    end
    panel:text(hour_x(i - 1), string.format("%02d:00", i - 1), COLORS.dim, { align = "c" })
    panel:text(hour_x(i - 1), string.format("\u{f058c}%.0f%%", rain), COLORS.blue, { align = "c", y = PANEL.LINE })
  end
  panel:next(2 * PANEL.LINE)
end

local function paint_week(panel, daily, selected)
  local height = 3 * PANEL.LINE + 30 + 2 * PANEL.GAP
  panel:clickable(height)
  for i, day in ipairs(daily.time) do
    local x, middle = (i - 1) * DAY, (i - 0.5) * DAY
    if i - 1 == selected then
      panel:rect(x, 0, DAY, height, COLORS.pill, PANEL.GAP)
      panel:rect(x, 0, DAY, height, COLORS.purple, PANEL.GAP, 1)
    end
    panel:text(middle, date(day, "%a"), COLORS.text, { align = "c", y = PANEL.GAP })
    panel:text(middle, M.sky(daily.weather_code[i], true).icon, COLORS.yellow, { align = "c", size = 22, y = 22 })
    panel:text(middle, degrees(daily.temperature_2m_max[i]), COLORS.text, { align = "c", bold = true, y = 52 })
    panel:text(middle, degrees(daily.temperature_2m_min[i]), COLORS.dim, { align = "c", y = 52 + PANEL.LINE })
  end
  panel:next(height)
end

--- Adds the panel to `host`. It opens once update() gave it the data of
--- Open-Meteo.
function M.attach(host)
  local self = setmetatable({ day = 0 }, Forecast)
  self.panel = PANEL.new(host, "weather", WIDTH, function(panel)
    local now, daily = self.data.current, self.data.daily
    local i = self.day + 1
    paint_now(panel, now)
    panel:line()
    panel:text(0, date(daily.time[i], "%A %d"), COLORS.text, { size = 13, bold = true })
    panel:text(WIDTH, string.format("Max %s  Min %s  Rain %.0f%%", degrees(daily.temperature_2m_max[i]),
      degrees(daily.temperature_2m_min[i]), daily.precipitation_probability_max[i] or 0), COLORS.text, { align = "r" })
    panel:next()
    paint_hours(panel, self.data.hourly, self.day, now)
    panel:line()
    paint_week(panel, daily, self.day)
  end, "right", function(x)
    self.day = math.max(0, math.min(6, x // DAY))
    self.panel:draw()
  end)
  return self
end

function Forecast:update(data)
  self.data = data
  self.panel:draw()
end

function Forecast:toggle()
  self.day = 0
  self.panel:toggle()
end

return M
