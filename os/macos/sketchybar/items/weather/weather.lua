local weather = SBAR.add("item", "weather", {
  position = "right",
  padding_left = UI.BLOCK_GAP,
  update_freq = 1200, -- 20 min
  icon = {
    font = { size = UI.ICON_SIZE + 6 },
    color = COLORS.yellow,
    padding_right = UI.GAP,
  },
  script = " "
})

local script_path = ITEMS_HOME .. "weather/weather.sh"
SBAR.exec("sketchybar --set weather script='" .. script_path .. "'")

weather:subscribe("mouse.clicked", function(env)
  SBAR.exec("open 'https://weather.com/weather/today/l/" .. "-23.13,-64.32" .. "'")
end)
