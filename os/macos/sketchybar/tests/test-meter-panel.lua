-- Prueba el gráfico braille y los colores de los paneles de los medidores sin
-- iniciar una barra.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path

UI = { STACKED_SIZE = 10, ITEM_GAP = 5, RADIUS = 9 }
FONT = { label_font = "Test", style_map = { Regular = "Regular", Bold = "Bold" } }
COLORS = { green = 0xff00ff00, yellow = 0xffffff00, red = 0xffff0000, purple = 1, text = 2, dim = 3,
  transparent = 0, popup = 4, pill = 5, frame = 6 }
local items = {}
SBAR = {
  add = function(_, name, ...)
    local props = select(select("#", ...), ...)
    local item = { name = name, props = props }
    function item:set(changes)
      for key, value in pairs(changes) do
        if type(value) == "table" then
          self.props[key] = self.props[key] or {}
          for k, v in pairs(value) do self.props[key][k] = v end
        else
          self.props[key] = value
        end
      end
    end
    function item:subscribe() end
    items[name] = item
    return item
  end,
  delay = function() end,
}

local PANEL = require("items.meters.panel")
assert(PANEL.gradient(0) == COLORS.green and PANEL.gradient(0.5) == COLORS.yellow and PANEL.gradient(1) == COLORS.red)
assert(PANEL.gradient(0.25) == 0xff80ff00, string.format("%x", PANEL.gradient(0.25)))

local panel = PANEL.new(SBAR.add("graph", "meter.cpu", 36, {}), "cpu")
assert(items["meter.cpu.panel.title"].props.icon.string == "┐cpu┌")
-- Panel rows never take the name of an item on the bar.
for name in pairs(items) do
  assert(name == "meter.cpu" or name == "popup.watcher" or name:find("^meter%.cpu%.panel%."), name)
end

-- Two rows of 100: 50 fills the lower row, 100 both, 0 shows nothing.
local graph = panel:graph("history", 2, 100)
graph:push(50)
graph:push(100)
graph:draw()
local top, base = items["meter.cpu.panel.history.1"].props.icon.string, items["meter.cpu.panel.history.2"].props.icon.string
assert(utf8.len(top) == PANEL.COLUMNS and utf8.len(base) == PANEL.COLUMNS)
-- The newest samples are on the right: left dot column 50 %, right 100 %.
assert(utf8.codepoint(base, utf8.offset(base, -1)) == 0x2800 | 0x47 | 0xb8)
assert(utf8.codepoint(top, utf8.offset(top, -1)) == 0x2800 | 0xb8)
assert(utf8.codepoint(top, 1) == 0x2800)
assert(items["meter.cpu.panel.history.1"].props.icon.color == COLORS.red)
assert(items["meter.cpu.panel.history.2"].props.icon.color == COLORS.green)

-- A graph that grows down fills from the top row.
local down = panel:graph("write", 2, nil, true)
down:push(1)
down:draw()
local first = items["meter.cpu.panel.write.1"].props.icon.string
assert(utf8.codepoint(first, utf8.offset(first, -1)) == 0x2800 | 0xb8)

-- Only the last two samples per column stay.
for _ = 1, 3 * PANEL.COLUMNS do graph:push(0) end
assert(#graph.samples == 2 * PANEL.COLUMNS)
print("ok - meter panel graphs and colors")
