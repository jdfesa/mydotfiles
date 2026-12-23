-- Prueba los paneles (helpers/panel.lua) sin iniciar una barra. Si panel_image
-- está compilado, comprueba también que entiende el dibujo y su tamaño.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path

local bar = require("tests.fake_bar")
HELPERS_HOME = config_dir .. "/helpers/"
-- The picture needs real colors.
COLORS = { green = 0xff00ff00, yellow = 0xffffff00, red = 0xffff0000, purple = 0xff0000ff,
  text = 0xffffffff, dim = 0xff888888, frame = 0xff555555, transparent = 0, popup = 0xff000000 }
local draws = bar.commands

local PANEL = require("helpers.panel")
assert(PANEL.gradient(0) == COLORS.green and PANEL.gradient(0.5) == COLORS.yellow and PANEL.gradient(1) == COLORS.red)
assert(PANEL.gradient(0.25) == 0xff80ff00, string.format("%x", PANEL.gradient(0.25)))

-- 14 points hold four columns of a graph.
local host = SBAR.add("item", "meter.cpu")
local function shown()
  return host.state.popup.drawing == true
end
local clicked
local panel = PANEL.new(host, "cpu", 14, function(panel)
  panel:text(0, "a\nEND\nb", COLORS.dim, { bold = true })
  panel:next()
  panel:squares(0, 50, 4)
  panel:next()
  panel:graph({ 9, 9, 9, 0, 0.1, 50, 100 }, 2, 100)
  panel:graph({ 1, 2 }, 2, nil, true)
end, { band = { y = 17, height = 28, click = function(x) clicked = x end } })

panel:draw()
assert(#draws == 0, "a closed panel is not drawn")

panel:toggle()
local command = draws[1].command
-- Only the last readings; any above zero shows; green below and red on top.
assert(command:find("\ndots 12 %d+ u 2 0xff00ff00 0xffff0000 0 1 4 8\n"), command)
-- Without a maximum the largest value fills the graph, which grows down.
assert(command:find("\ndots 12 %d+ d 2 0xff00ff00 0xffff0000 0 0 4 8\n"), command)
assert(command:find("\nsquares 12 %d+ 0xff00ff00 0xffaaff00 0xff555555 0xff555555\n"), command)
-- No text can end the list of shapes and reach the shell.
assert(command:find("\ntext 12 17 l 12 Bold 0xff888888 a END b\n", 1, true), command)
local width, height = command:match("size (%d+) (%d+)\n")
assert(width == "38" and height % 2 == 0, "an odd height blurs the picture")

assert(not shown(), "the popup waits for its first drawing")
draws[1].callback("", 0)
assert(shown())
-- The items of the popup are as high as the picture.
local function item_height(name) return bar.items["meter.cpu.panel." .. name].state.background.height end
assert(item_height("top") + item_height("band") + item_height("rest") == tonumber(height))
-- A click in the band comes as a place in the content: 38 points, less the margin.
bar.send("meter.cpu.panel.band", "mouse.clicked", { PERCENTAGE = "50" })
assert(clicked == 7)

-- A drawing that ends after closing the panel does not open it again.
panel:toggle()
assert(not shown())
panel:toggle()
panel:toggle()
draws[2].callback("", 0)
assert(not shown())
print("ok - panel shapes and popup")

local binary = io.open(config_dir .. "/helpers/panel_image/bin/panel_image")
if not binary then
  print("skipped - panel_image is not built")
  return
end
binary:close()
local file = os.tmpname()
local errors = io.popen((command:gsub("' '[^']+' <<", "' '" .. file .. "' 2>&1 <<")))
local output = errors:read("a")
assert(errors:close() and output == "", output)
local header = assert(io.open(file, "rb")):read(24)
os.remove(file)
assert(header:sub(2, 4) == "PNG")
local w, h = string.unpack(">I4I4", header, 17)
assert(w == tonumber(width) and h == tonumber(height), w .. "x" .. h)
print("ok - panel_image draws the panel")
