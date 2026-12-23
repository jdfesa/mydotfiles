-- Date over time, like the reference bar.
local stack = require("helpers.stack")

local clock = stack.add("clock", "right", UI.ITEM_GAP,
  { size = UI.STACKED_SIZE, y = 6, label = { align = "center" } },
  { size = UI.STACKED_SIZE, y = -6, label = { align = "center" }, update_freq = 10, updates = true })

clock.bottom:subscribe({ "forced", "routine", "system_woke" }, function()
  clock:set({ string = os.date("%a %y%m%d") }, { string = os.date("%H:%M") })
end)

for _, item in ipairs({ clock.top, clock.bottom }) do
  item:subscribe("mouse.clicked", function()
    SBAR.exec("open -a Calendar")
  end)
end
