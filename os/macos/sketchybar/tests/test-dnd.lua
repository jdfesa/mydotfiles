-- Prueba el ícono y los clics de No molestar sin iniciar una barra ni cambiar el
-- Focus del sistema.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path

local bar = require("tests.fake_bar")
require("items.dnd.dnd")
local dnd = bar.items.dnd.state

local function is_on()
  assert((dnd.icon.color == "purple") == dnd.label.drawing, "the color and the text go together")
  return dnd.label.drawing
end

-- The moon is there before the first answer, and when it is off.
assert(dnd.drawing ~= false and dnd.icon.color == "dim" and not is_on())
for result, on in pairs({
  ["[{"] = true,
  ["[]"] = false,
  [""] = false,
  ["/U"] = false, -- an error of plutil, "/Users/…": no file or no records in it
}) do
  bar.send("dnd", "routine")
  bar.last_command().callback(result, 0)
  assert(is_on() == on, result)
end

-- A click changes it and asks for the state once that ends.
bar.send("dnd", "mouse.clicked", { BUTTON = "left" })
local click = bar.last_command()
assert(click.command:find("shortcuts run 'Set Focus' </dev/null", 1, true))
assert(click.command:find("|| open .*Focus%-Settings"), "without the shortcut, the settings")
click.callback("", 0)
assert(bar.last_command().command:find("Assertions.json", 1, true))
bar.last_command().callback("[{", 0)
assert(is_on())

bar.send("dnd", "mouse.clicked", { BUTTON = "right" })
assert(bar.last_command().command:find("^open .*Focus%-Settings"))
print("ok - Do Not Disturb icon and clicks")
