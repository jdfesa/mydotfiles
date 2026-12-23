-- Do Not Disturb: a dim moon, purple and with "DND" while a Focus is on, like
-- the Debian bar. Click: turns it on or off. Right click: the Focus settings.
-- shortcut: macOS keeps the Focus state in a private file that only exists
-- while a Focus is on; replace this if a release moves or renames it.
local ASSERTIONS = (os.getenv("HOME") or "~") .. "/Library/DoNotDisturb/DB/Assertions.json"
local QUERY = "/usr/bin/plutil -extract data.0.storeAssertionRecords json -o - '" .. ASSERTIONS .. "' 2>/dev/null | head -c 2"
-- No command of macOS changes a Focus, but one runs a shortcut that does; the
-- README explains how to create it. It reads its input to the end: give it none.
local TOGGLE = "/usr/bin/shortcuts run 'Toggle Do Not Disturb' </dev/null 2>/dev/null"
local SETTINGS = "open 'x-apple.systempreferences:com.apple.Focus-Settings.extension'"

local dnd = SBAR.add("item", "dnd", {
  position = "right",
  padding_left = 6,
  icon = { string = "\u{1001ba}", color = COLORS.dim },
  label = { drawing = false, string = "DND", color = COLORS.purple, padding_left = 2 },
  update_freq = 10,
})

local function update()
  SBAR.exec(QUERY, function(result)
    -- plutil prints its errors on stdout; only a list with records means on.
    local on = tostring(result):match("^%[[^%]]") ~= nil
    dnd:set({ icon = { color = on and COLORS.purple or COLORS.dim }, label = { drawing = on } })
  end)
end
dnd:subscribe({ "routine", "forced", "system_woke" }, update)

dnd:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    SBAR.exec(SETTINGS)
  else
    -- The settings too while the shortcut does not exist.
    SBAR.exec(TOGGLE .. " || " .. SETTINGS, update)
  end
end)
