local weather = SBAR.add("item", "weather", {
  position = "right",
  padding_left = UI.ITEM_GAP,
  update_freq = 1200, -- 20 min
  icon = {
    color = COLORS.yellow,
    padding_right = 2,
  },
  script = " "
})

local script_path = ITEMS_HOME .. "weather/weather.sh"
SBAR.exec("sketchybar --set weather script='" .. script_path .. "'")

weather:subscribe("mouse.clicked", function(env)
  SBAR.exec("open 'https://weather.com/weather/today/l/" .. "-23.13,-64.32" .. "'")
end)
