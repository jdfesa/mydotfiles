-- btop style panels below the meters, like the Debian bar
-- (os/linux/wayland/quickshell/bar/BtopPopup.qml): a purple frame with the
-- title on top, braille graphs from green at the base to red at the top, usage
-- bars and values. Each row is a popup item with two texts, so two colors.
local POPUP = require("helpers.popup")

local M = {}

local SIZE = UI.STACKED_SIZE + 2
-- 40 characters of text, without the padding at both sides of the panel.
local WIDTH = math.ceil(40 * SIZE * 0.602)
-- Characters of a braille graph, two samples each: macOS draws them with Apple
-- Braille, wider than the text.
M.COLUMNS = WIDTH // (SIZE * 0.6836) | 0
local NAME, VALUE = 110, 94
local PADDING = 12
local ROW_HEIGHT = 18

local function font(style)
  return { family = FONT.label_font, style = FONT.style_map[style], size = SIZE }
end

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

--- A panel below `host`, with `title` set in its top line.
function M.new(host, title)
  local panel = setmetatable({ host = host, graphs = {} }, Panel)
  POPUP.attach(host, "right", 1) -- each row sets its own height
  panel:text("title", { name = "┐" .. title .. "┌", color = COLORS.purple, full = true })
  return panel
end

--- An empty row, to separate groups of rows.
function Panel:space(key, height)
  SBAR.add("item", self.host.name .. ".panel." .. key, {
    position = "popup." .. self.host.name,
    icon = { drawing = false },
    label = { drawing = false },
    background = { drawing = true, color = COLORS.transparent, height = height or 6 },
  })
end

--- A row with a name on the left and a value on the right, or one text that
--- takes the whole row with `full`.
function Panel:text(key, props)
  props = props or {}
  local value_width = props.value_width or VALUE
  return SBAR.add("item", self.host.name .. ".panel." .. key, {
    position = "popup." .. self.host.name,
    icon = {
      string = props.name or "",
      color = props.color or COLORS.text,
      font = font(props.bold and "Bold" or "Regular"),
      width = PADDING + (props.full and WIDTH + PADDING or WIDTH - value_width),
      padding_left = PADDING,
    },
    label = {
      drawing = not props.full,
      color = COLORS.dim,
      font = font("Regular"),
      width = value_width + PADDING,
      align = props.align or "right",
      padding_right = PADDING,
    },
    background = { drawing = true, color = COLORS.transparent, height = ROW_HEIGHT },
  })
end

--- A usage bar: the name and percentage, the bar, and a value in grey.
function Panel:bar(key)
  local bar = SBAR.add("slider", self.host.name .. ".panel." .. key, WIDTH - NAME - VALUE, {
    position = "popup." .. self.host.name,
    icon = { font = font("Regular"), color = COLORS.text, width = PADDING + NAME, padding_left = PADDING },
    label = { font = font("Regular"), color = COLORS.dim, width = VALUE + PADDING, align = "right", padding_right = PADDING },
    slider = {
      percentage = 0,
      highlight_color = COLORS.green,
      knob = { drawing = false },
      background = { height = 6, corner_radius = 3, color = COLORS.frame },
    },
    background = { drawing = true, color = COLORS.transparent, height = ROW_HEIGHT },
  })
  return {
    set = function(_, name, percent, value, value_color)
      percent = math.max(0, math.min(100, percent))
      bar:set({
        icon = { string = string.format("%-9s %4s", name, math.floor(percent + 0.5) .. "%") },
        slider = { percentage = percent, highlight_color = M.gradient(percent / 100) },
        label = { string = value or "", color = value_color or COLORS.dim },
      })
    end,
  }
end

-- Braille dots that fill one to four steps of a column, from the base.
local LEFT = { [false] = { 0x40, 0x44, 0x46, 0x47 }, [true] = { 0x01, 0x03, 0x07, 0x47 } }
local RIGHT = { [false] = { 0x80, 0xa0, 0xb0, 0xb8 }, [true] = { 0x08, 0x18, 0x38, 0xb8 } }

--- Values over time in braille, two samples per character. `maximum` nil
--- scales the graph to its largest value; `inverted` grows down from the top,
--- for the lower graph of a pair.
function Panel:graph(key, rows, maximum, inverted)
  local graph = { samples = {}, rows = {} }
  for i = 1, rows do
    -- Rows counted from the base of the graph.
    local level = inverted and i - 1 or rows - i
    graph.rows[i] = {
      level = level,
      item = SBAR.add("item", self.host.name .. ".panel." .. key .. "." .. i, {
        position = "popup." .. self.host.name,
        icon = {
          color = M.gradient(level / math.max(1, rows - 1)),
          font = font("Regular"),
          width = WIDTH + 2 * PADDING,
          padding_left = PADDING,
        },
        label = { drawing = false },
      }),
    }
  end

  function graph:push(value)
    table.insert(self.samples, tonumber(value) or 0)
    if #self.samples > 2 * M.COLUMNS then
      table.remove(self.samples, 1)
    end
  end

  function graph:draw()
    local top = maximum or math.max(1, table.unpack(self.samples))
    local padding = 2 * M.COLUMNS - #self.samples
    local function sample(i)
      return i > padding and self.samples[i - padding] or 0
    end
    for _, row in ipairs(self.rows) do
      local function steps(value)
        -- Any value above zero shows at least one dot.
        local total = value > 0 and math.max(1, math.min(4 * rows, math.floor(value / top * 4 * rows + 0.5))) or 0
        return math.max(0, math.min(4, total - 4 * row.level))
      end
      local chars = {}
      for i = 1, 2 * M.COLUMNS, 2 do
        local left, right = steps(sample(i)), steps(sample(i + 1))
        chars[#chars + 1] = utf8.char(0x2800 | (LEFT[inverted == true][left] or 0) | (RIGHT[inverted == true][right] or 0))
      end
      row.item:set({ icon = { string = table.concat(chars) } })
    end
  end

  table.insert(self.graphs, graph)
  return graph
end

--- Opens or closes the panel; while open, `refresh` runs every `seconds`.
function Panel:toggle(seconds, refresh)
  local panel = self
  POPUP.toggle(self.host, function()
    panel.open = true
    for _, graph in ipairs(panel.graphs) do
      graph:draw()
    end
    if refresh then
      panel.stop = POPUP.every(seconds, refresh)
    end
  end, function()
    panel.open = false
    if panel.stop then
      panel.stop()
      panel.stop = nil
    end
  end)
end

M.WIDTH = WIDTH
return M
