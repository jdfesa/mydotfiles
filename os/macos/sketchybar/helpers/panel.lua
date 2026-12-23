-- Panels like the btop style popups of the Debian bar
-- (os/linux/wayland/quickshell/bar/BtopPopup.qml): a purple frame with the title
-- set into its top line. The rows of a SketchyBar popup have two colors each, so
-- panel_image draws the whole panel and the popup shows the picture.
local POPUP = require("helpers.popup")

-- A character and a line of text, the space between two rows, the gap between
-- groups of rows and the margin around the content.
local M = { CHAR = 7, LINE = 17, SPACING = 2, GAP = 5, MARGIN = 12 }

local TEXT_SIZE = 12
local IMAGE = HELPERS_HOME .. "panel_image/bin/panel_image"
local FOLDER = os.getenv("TMPDIR") or "/tmp/"

local function mix(a, b, f)
  local color = 0xff000000
  for shift = 0, 16, 8 do
    local x, y = (a >> shift) & 0xff, (b >> shift) & 0xff
    color = color | (math.floor(x + (y - x) * f + 0.5) << shift)
  end
  return color
end

--- Green, then yellow, then red as `t` goes from 0 to 1, like btop.
function M.gradient(t)
  t = math.max(0, math.min(1, t))
  return t < 0.5 and mix(COLORS.green, COLORS.yellow, 2 * t) or mix(COLORS.yellow, COLORS.red, 2 * t - 1)
end

local Panel = {}
Panel.__index = Panel

--- A panel below `host`, with `width` points of content. `paint(panel)` adds the
--- content, from panel.y down, every time the panel is drawn.
function M.new(host, title, width, paint)
  POPUP.attach(host, "center")
  host:set({ popup = { horizontal = true, background = { border_width = 0 } } })
  -- A popup only shows with an item in it.
  SBAR.add("item", host.name .. ".panel", {
    position = "popup." .. host.name,
    width = width + 2 * M.MARGIN,
    icon = { drawing = false },
    label = { drawing = false },
  })
  return setmetatable({
    host = host,
    title = title,
    width = width,
    paint = paint,
    file = FOLDER .. "sketchybar." .. host.name .. ".png",
  }, Panel)
end

function Panel:shape(format, ...)
  table.insert(self.shapes, string.format(format, ...))
end

--- Text at `x` points from the left of the content. `style` can have align
--- ("l", "c" or "r": what `x` is of the text), size and bold.
function Panel:text(x, string, color, style)
  style = style or {}
  self:shape("text %d %d %s %d %s 0x%08x %s", M.MARGIN + x, self.y + (style.y or 0), style.align or "l",
    style.size or TEXT_SIZE, style.bold and "Bold" or "Regular", color or COLORS.text, (tostring(string):gsub("\n", " ")))
end

--- A usage bar: squares from green to red, and the rest dimmed.
function Panel:squares(x, percent, cells)
  local filled = math.floor(math.max(0, math.min(100, percent)) / 100 * cells + 0.5)
  local colors = {}
  for i = 1, cells do
    colors[i] = string.format("0x%08x", i <= filled and M.gradient((i - 1) / (cells - 1)) or COLORS.frame)
  end
  self:shape("squares %d %d %s", M.MARGIN + x, self.y, table.concat(colors, " "))
end

--- Values over time as columns of dots, green at the base and red at the top,
--- four steps in each of the `rows`. `maximum` nil scales them to the largest;
--- `inverted` grows down, for the lower graph of a pair.
function Panel:graph(samples, rows, maximum, inverted)
  local top = maximum or math.max(1, table.unpack(samples))
  local columns = (self.width + 2) // 4
  local values = {}
  for level = 0, rows - 1 do
    values[#values + 1] = string.format("0x%08x", M.gradient(level / math.max(1, rows - 1)))
  end
  for i = #samples - columns + 1, #samples do
    local value = samples[i] or 0
    -- Any value above zero shows at least one dot.
    values[#values + 1] = value > 0 and math.max(1, math.min(4 * rows, math.floor(value / top * 4 * rows + 0.5))) or 0
  end
  self:shape("dots %d %d %s %d %s", M.MARGIN, self.y, inverted and "d" or "u", rows, table.concat(values, " "))
  self:next(12 * rows)
end

--- Goes down one line of text, or `height` points.
function Panel:next(height)
  self.y = self.y + (height or M.LINE) + M.SPACING
end

--- Draws the panel again, if it is open.
function Panel:draw()
  if not self.open then
    return
  end
  self.shapes, self.y = {}, M.LINE
  self.paint(self)

  local width, height = self.width + 2 * M.MARGIN, self.y - M.SPACING + M.MARGIN
  -- SketchyBar centers the picture in the popup: an odd height would blur it.
  height = height + height % 2
  local middle, left = M.LINE // 2, 2 * M.MARGIN + M.CHAR // 2
  local right = left + (utf8.len(self.title) + 1) * M.CHAR
  table.insert(self.shapes, 1, string.format("size %d %d", width, height))
  self:shape("rect %d %d %d %d 0x%08x %d 1", M.GAP, middle, width - 2 * M.GAP, height - middle - M.GAP, COLORS.purple, M.GAP)
  -- ┐title┌, with the ends of the brackets on the line of the frame.
  self:shape("erase %d %d %d 1", left + 1, middle, right - left - 1)
  self:shape("rect %d %d 1 %d 0x%08x 0 0", left, middle, middle, COLORS.purple)
  self:shape("rect %d %d 1 %d 0x%08x 0 0", right, middle, middle, COLORS.purple)
  self.y = 0
  self:text(left + M.CHAR // 2 + 1 - M.MARGIN, self.title, COLORS.text, { bold = true })

  local command = "'" .. IMAGE .. "' '" .. self.file .. "' <<'END'\n" .. table.concat(self.shapes, "\n") .. "\nEND"
  SBAR.exec(command, function(_, exit_code)
    if exit_code ~= 0 then
      print("panel_image failed with code " .. tostring(exit_code) .. " for " .. self.host.name)
    elseif self.open then
      self.host:set({ popup = { background = { image = { string = self.file } } } })
      self.show()
    end
  end)
end

--- Opens or closes the panel. `refresh` reads what it shows and draws it; the
--- panel appears with its first drawing.
function Panel:toggle(refresh)
  POPUP.toggle(self.host, function(show)
    self.open, self.show = true, show
    if refresh then
      refresh()
    else
      self:draw()
    end
  end, function()
    self.open = false
  end)
end

return M
