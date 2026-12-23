-- Temperature and the rain expected in the next two hours, from Open-Meteo, like
-- the Debian bar (Weather.qml). Click: the forecast. Right click: weather.com.
local POPUP = require("helpers.popup")
local FORECAST = require("items.weather.forecast")

-- Same place as the Debian bar, rounded to the city.
local LATITUDE, LONGITUDE = "-23.13", "-64.32"
local URL = "https://api.open-meteo.com/v1/forecast?latitude=" .. LATITUDE .. "&longitude=" .. LONGITUDE
  .. "&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day"
  .. "&hourly=temperature_2m,precipitation_probability,precipitation"
  .. "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max&timezone=auto"

local weather = SBAR.add("item", "weather", {
  position = "right",
  padding_left = UI.ITEM_GAP,
  icon = { string = "\u{e370}", color = COLORS.yellow, padding_right = 2 },
  label = { string = "--°C" },
  update_freq = 1200, -- 20 min
})
local forecast = FORECAST.attach(weather)

local retrying = false
local update

-- Without a network, for example after waking up, it tries again every minute
-- and keeps the last data.
local function retry()
  if not retrying then
    retrying = true
    SBAR.delay(60, function()
      retrying = false
      update()
    end)
  end
end

function update()
  SBAR.exec("/usr/bin/curl -m 8 --fail -sS '" .. URL .. "' 2>/dev/null", function(data, exit_code)
    if exit_code ~= 0 or type(data) ~= "table" or not data.current then
      retry()
      return
    end
    local now = data.current
    -- The hours start at midnight.
    local hour = tonumber(now.time:sub(12, 13))
    local rain = (data.hourly.precipitation[hour + 1] or 0) + (data.hourly.precipitation[hour + 2] or 0)
    weather:set({
      icon = { string = FORECAST.sky(now.weather_code, now.is_day == 1).icon },
      label = {
        string = string.format("%.0f°C", now.temperature_2m) .. (rain > 0.05 and string.format(" %.1fmm", rain) or ""),
      },
    })
    forecast:update(data)
  end)
end
weather:subscribe({ "routine", "forced", "system_woke" }, update)

weather:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" or not forecast.data then
    POPUP.close()
    SBAR.exec("open 'https://weather.com/weather/today/l/" .. LATITUDE .. "," .. LONGITUDE .. "'")
  else
    forecast:toggle()
  end
end)
