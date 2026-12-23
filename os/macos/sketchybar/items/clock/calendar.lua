-- A month with today marked, like the calendar of the Debian bar
-- (CalendarPanel.qml). Single arrows: another month; double arrows: another year.
local PANEL = require("helpers.panel")

local CELL, ROW = 40, 28
local WIDTH = 7 * CELL
-- Weeks start on Monday.
local DAYS = { "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun" }
-- The width of an arrow, and what each one adds in months.
local ARROW = 34
local ARROWS = {
  { x = 0, icon = "\u{f100}", months = -12 },
  { x = ARROW, icon = "\u{f104}", months = -1 },
  { x = WIDTH - 2 * ARROW, icon = "\u{f105}", months = 1 },
  { x = WIDTH - ARROW, icon = "\u{f101}", months = 12 },
}

local M = {}

--- The 42 days of the six weeks around a month, as os.date tables.
function M.days(year, month)
  -- Noon, because the clock can change at midnight. os.time sorts out a day 0 or
  -- a month 13.
  local first = os.date("*t", os.time({ year = year, month = month, day = 1, hour = 12 }))
  local before = (first.wday + 5) % 7
  local days = {}
  for i = 1, 42 do
    days[i] = os.date("*t", os.time({ year = year, month = month, day = i - before, hour = 12 }))
  end
  return days
end

--- Adds the calendar to `host`; returns the function that opens and closes it.
function M.attach(host)
  -- Months from today to the month in view.
  local offset = 0
  local panel
  panel = PANEL.new(host, "calendar", WIDTH, function(self)
    local today = os.date("*t")
    local shown = os.date("*t", os.time({ year = today.year, month = today.month + offset, day = 1, hour = 12 }))
    -- Text in the middle of a cell.
    local middle = { align = "c", y = (ROW - PANEL.LINE) // 2 }

    for _, arrow in ipairs(ARROWS) do
      self:text(arrow.x + ARROW // 2, arrow.icon, COLORS.text, { align = "c", size = 16, y = 3 })
    end
    self:text(WIDTH // 2, os.date("%B %Y", os.time(shown)), COLORS.text, { align = "c", y = middle.y, bold = true })
    self:next(ROW)
    self:line()

    for i, day in ipairs(DAYS) do
      self:text((i - 1) * CELL + CELL // 2, day, COLORS.dim, middle)
    end
    self:next(ROW)

    local top = self.y
    for i, day in ipairs(M.days(shown.year, shown.month)) do
      local x = (i - 1) % 7 * CELL
      self.y = top + (i - 1) // 7 * ROW
      local is_today = day.yday == today.yday and day.year == today.year
      if is_today then
        self:rect(x + 1, 1, CELL - 2, ROW - 2, COLORS.purple, PANEL.GAP)
      end
      self:text(x + CELL // 2, day.day, is_today and COLORS.base or day.month == shown.month and COLORS.text or COLORS.frame, middle)
    end
    self:next(ROW)
  end, {
    align = "right",
    band = {
      y = PANEL.LINE,
      height = ROW,
      click = function(x)
        for _, arrow in ipairs(ARROWS) do
          if x >= arrow.x and x < arrow.x + ARROW then
            offset = offset + arrow.months
            panel:draw()
          end
        end
      end,
    },
  })
  return function()
    offset = 0
    panel:toggle()
  end
end

return M
