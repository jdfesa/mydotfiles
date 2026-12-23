-- Do Not Disturb: a purple moon with "DND" while it is on, hidden when off,
-- like the reference bar. Click: the Focus settings, as no command of macOS
-- turns it off.
-- shortcut: macOS keeps the Focus state in a private file that only exists
-- while a Focus is on; replace this if a release moves or renames it.
local ASSERTIONS = (os.getenv("HOME") or "~") .. "/Library/DoNotDisturb/DB/Assertions.json"
local QUERY = "/usr/bin/plutil -extract data.0.storeAssertionRecords json -o - '" .. ASSERTIONS .. "' 2>/dev/null | head -c 2"

local dnd = SBAR.add("item", "dnd", {
  position = "right",
  drawing = false,
  padding_left = 6,
  icon = { string = "\u{1001ba}", color = COLORS.purple },
  label = { string = "DND", color = COLORS.purple, padding_left = 2 },
  update_freq = 10,
  updates = true,
})

dnd:subscribe("mouse.clicked", function()
  SBAR.exec("open 'x-apple.systempreferences:com.apple.Focus-Settings.extension'")
end)

dnd:subscribe({ "routine", "forced", "system_woke" }, function()
  SBAR.exec(QUERY, function(result)
    -- plutil prints its errors on stdout; only a list with records means on.
    dnd:set({ drawing = tostring(result):match("^%[[^%]]") ~= nil })
  end)
end)
