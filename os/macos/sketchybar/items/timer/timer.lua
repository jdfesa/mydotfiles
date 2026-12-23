-- Stopwatch, timers and sit/stand cycles. Click: the menu. timer.py counts in
-- the background and writes the time in this item's label, so a timer goes on
-- when the bar reloads.
local POPUP = require("helpers.popup")

local TIMER = 'python3 "$CONFIG_DIR/items/timer/timer.py" '

local timer = SBAR.add("item", "timer", {
  icon = { string = "\u{f2f2}", padding_left = 2 },
  label = { string = "", padding_left = UI.ITEM_GAP },
  padding_right = UI.ITEM_GAP,
})

local menu = POPUP.menu(timer, "left", 230)
menu:fill({
  { name = "Sit 30 min / Stand 10 min", command = TIMER .. "cycle sit=1800 stand=600" },
  { name = "Stand 10 min / Sit 30 min", command = TIMER .. "cycle stand=600 sit=1800" },
  {},
  { name = "Timer 5 min", command = TIMER .. "down 300" },
  { name = "Timer 10 min", command = TIMER .. "down 600" },
  { name = "Timer 20 min", command = TIMER .. "down 1200" },
  { name = "Timer 30 min", command = TIMER .. "down 1800" },
  { name = "Timer 60 min", command = TIMER .. "down 3600" },
  { name = "Custom…", command = '"$CONFIG_DIR/items/timer/custom_timer.sh"' },
  { name = "Stopwatch", command = TIMER .. "up" },
  {},
  { name = "Stop", color = COLORS.red, command = TIMER .. "stop" },
})

timer:subscribe("mouse.clicked", function()
  menu:toggle()
end)
