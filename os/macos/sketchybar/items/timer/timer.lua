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
POPUP.attach(timer, "left")

local MENU = {
  { "Sit 30 min / Stand 10 min", TIMER .. "cycle sit=1800 stand=600" },
  { "Stand 10 min / Sit 30 min", TIMER .. "cycle stand=600 sit=1800" },
  { "Timer 5 min", TIMER .. "down 300" },
  { "Timer 10 min", TIMER .. "down 600" },
  { "Timer 20 min", TIMER .. "down 1200" },
  { "Timer 30 min", TIMER .. "down 1800" },
  { "Timer 60 min", TIMER .. "down 3600" },
  { "Custom…", '"$CONFIG_DIR/items/timer/custom_timer.sh"' },
  { "Stopwatch", TIMER .. "up" },
  { "Stop", TIMER .. "stop", COLORS.red },
}
for i, entry in ipairs(MENU) do
  POPUP.row(timer, "timer.menu." .. i, { name = entry[1], value = false, color = entry[3], command = entry[2] })
end

timer:subscribe("mouse.clicked", function()
  POPUP.toggle(timer)
end)
