-- Do Not Disturb: a dim moon when off, purple with "DND" when on.
-- shortcut: macOS keeps the Focus state in a private file that only exists
-- while a Focus is on; replace this if a release moves or renames it.
local ASSERTIONS = (os.getenv("HOME") or "~") .. "/Library/DoNotDisturb/DB/Assertions.json"
local QUERY = "/usr/bin/plutil -extract data.0.storeAssertionRecords json -o - '" .. ASSERTIONS .. "' 2>/dev/null | head -c 2"

local dnd = SBAR.add("item", "dnd", {
  position = "right",
  padding_left = UI.MARGIN,
  icon = { string = "\u{f186}", color = COLORS.dim },
  label = {
    string = "DND",
    drawing = false,
    color = COLORS.purple,
    font = { size = UI.SMALL_SIZE },
    padding_left = UI.GAP,
  },
  update_freq = 10,
})

dnd:subscribe({ "routine", "forced", "system_woke" }, function()
  SBAR.exec(QUERY, function(result)
    -- plutil prints its errors on stdout; only a list with records means on.
    local on = tostring(result):match("^%[[^%]]") ~= nil
    dnd:set({
      icon = { color = on and COLORS.purple or COLORS.dim },
      label = { drawing = on },
    })
  end)
end)
