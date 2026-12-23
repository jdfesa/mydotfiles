-- Prueba los días y las flechas del calendario sin iniciar una barra.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path
local bar = require("tests.fake_bar")
HELPERS_HOME = config_dir .. "/helpers/"
COLORS = setmetatable({}, { __index = function() return 0xff000000 end })
local CALENDAR = require("items.clock.calendar")

local function date(day)
  return string.format("%04d-%02d-%02d", day.year, day.month, day.day)
end
-- Six weeks from Monday to Sunday, with the days of the months around.
for _, case in ipairs({
  { 2026, 12, "2026-11-30", "2027-01-10" }, -- starts on a Tuesday
  { 2027, 2, "2027-02-01", "2027-03-14" }, -- starts on a Monday
  { 2026, 11, "2026-10-26", "2026-12-06" }, -- starts on a Sunday
  { 2028, 2, "2028-01-31", "2028-03-12" }, -- leap year
}) do
  local days = CALENDAR.days(case[1], case[2])
  assert(#days == 42 and days[1].wday == 2 and days[42].wday == 1)
  assert(date(days[1]) == case[3] and date(days[42]) == case[4], date(days[1]) .. " " .. date(days[42]))
end

local toggle = CALENDAR.attach(SBAR.add("item", "clock"))
local function month_in_view()
  return bar.last_command().command:match("Bold %S+ (%u%l+ %d%d%d%d)\n")
end
local function months_from_now(months)
  local today = os.date("*t")
  return os.date("%B %Y", os.time({ year = today.year, month = today.month + months, day = 1, hour = 12 }))
end
-- A click at this place of the content, 280 points wide with a margin of 12.
local function click(x)
  bar.send("clock.panel.strip", "mouse.clicked", { PERCENTAGE = tostring((x + 12) * 100 // 304) })
end
toggle()
assert(month_in_view() == months_from_now(0), month_in_view())
click(263)
assert(month_in_view() == months_from_now(12))
click(229)
assert(month_in_view() == months_from_now(13))
click(17)
click(51)
assert(month_in_view() == months_from_now(0))
local drawings = #bar.commands
click(140)
assert(#bar.commands == drawings, "the name of the month is not a button")
click(51)
assert(month_in_view() == months_from_now(-1))
-- It opens again on the current month.
toggle()
toggle()
assert(month_in_view() == months_from_now(0))
print("ok - calendar days and arrows")
