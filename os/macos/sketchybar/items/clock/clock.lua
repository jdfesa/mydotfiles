-- Date over time, like the Debian bar.
local stack = require("helpers.stack")

local clock = stack.add("clock", "right", UI.SMALL_SIZE, UI.BLOCK_GAP, {
  label = { align = "center" },
}, {
  label = { align = "center" },
  update_freq = 10,
  updates = true,
})

clock.bottom:subscribe({ "forced", "routine", "system_woke" }, function()
  clock:set({ string = os.date("%a %d-%m-%y") }, { string = os.date("%H:%M") })
end)

for _, item in ipairs({ clock.top, clock.bottom }) do
  item:subscribe("mouse.clicked", function()
    SBAR.exec("open -a Calendar")
  end)
end
