-- Date over time, like the reference bar. Click: the calendar. Right click: the
-- Calendar app.
local POPUP = require("helpers.popup")
local CALENDAR = require("items.clock.calendar")
local stack = require("helpers.stack")

local clock = stack.add("clock", "right", UI.ITEM_GAP,
  { size = UI.STACKED_SIZE, y = 6, label = { align = "center" } },
  { size = UI.STACKED_SIZE, y = -6, label = { align = "center" }, update_freq = 10, updates = true })

clock.bottom:subscribe({ "forced", "routine", "system_woke" }, function()
  clock:set({ string = os.date("%a %y%m%d") }, { string = os.date("%H:%M") })
end)

local toggle_calendar = CALENDAR.attach(clock.bottom)
for _, item in ipairs({ clock.top, clock.bottom }) do
  item:subscribe("mouse.clicked", function(env)
    if env.BUTTON == "right" then
      POPUP.close()
      SBAR.exec("open -a Calendar")
    else
      toggle_calendar()
    end
  end)
end
