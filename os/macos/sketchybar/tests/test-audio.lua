-- Prueba el micrófono, el volumen y el menú de dispositivos sin iniciar una barra
-- ni cambiar el audio.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path
local bar = require("tests.fake_bar")
ICONS = { volume = { _100 = "100", _66 = "66", _33 = "33", _10 = "10", _0 = "0" } }
AUDIO_OUTPUT_NAMES = { ["USB Adapter"] = "Speakers" }

require("items.microphone.microphone")
require("items.volume.volume")
-- The microphone starts muted, but only the first time after a boot.
local start = bar.last_command().command
for _, command in ipairs(bar.commands) do
  start = command.command:find("-m mute", 1, true) and command.command or start
end
assert(start:find('[ -e "$mark" ] || {', 1, true) and start:find("-t input -m mute", 1, true))
bar.wait()
assert(bar.last_command().command:find("audio_watch", 1, true))

local function audio(changes)
  local env = { INPUT = "HyperX SoloCast", INPUT_VOLUME = "81", INPUT_MUTED = "1", OUTPUT = "USB Adapter", OUTPUT_VOLUME = "57", OUTPUT_MUTED = "0" }
  for key, value in pairs(changes or {}) do env[key] = value end
  bar.send("mic", "audio_change", env)
  bar.send("widgets.volume", "audio_change", env)
end
local function open(name)
  local popup = bar.items[name].state.popup
  return popup.drawing == true
end
audio()
assert(bar.items["mic.top"].state.label.string == "HyperX-81" and bar.items["mic.top"].state.label.color == "red")
assert(bar.items["mic.bottom"].state.label.string == "Speakers")
assert(bar.items["widgets.volume"].state.icon.string == "66")
assert(not open("widgets.volume"), "the first state is not a change")

-- The name and the icon mute the microphone.
for _, name in ipairs({ "mic", "mic.top", "mic.bottom" }) do
  bar.send(name, "mouse.clicked", { BUTTON = "left" })
  assert(table.remove(bar.commands).command:find("-t input -m toggle", 1, true), name)
end
audio({ INPUT_MUTED = "0", INPUT_VOLUME = "" })
assert(bar.items["mic.top"].state.label.string == "HyperX-?" and bar.items["mic"].state.icon.color == "blue")
audio({ INPUT = "", INPUT_VOLUME = "" })
assert(bar.items["mic.top"].state.label.string == "No input")
audio()

-- A change shows the level for two seconds; another device is not a change.
audio({ OUTPUT_VOLUME = "60" })
assert(open("widgets.volume") and bar.items["widgets.volume.level"].state.slider.percentage == 60)
bar.wait()
assert(not open("widgets.volume"))
audio({ OUTPUT = "DP", OUTPUT_VOLUME = "20" })
assert(not open("widgets.volume"))
-- It stays while the pointer is over it.
audio({ OUTPUT = "DP", OUTPUT_VOLUME = "25" })
bar.send("widgets.volume.level", "mouse.entered")
bar.wait()
assert(open("widgets.volume"))
bar.send("widgets.volume.level", "mouse.exited")
bar.wait()
assert(not open("widgets.volume"))

-- The wheel adds up while the first step is still being applied, up to 100.
audio({ OUTPUT_VOLUME = "92" })
for _, level in ipairs({ 97, 100, 100 }) do
  bar.send("widgets.volume", "mouse.scrolled", { SCROLL_DELTA = "2" })
  assert(bar.last_command().command == "osascript -e 'set volume output volume " .. level .. "'")
end
bar.send("mic", "mouse.scrolled", { SCROLL_DELTA = "-1" })
assert(bar.last_command().command == "osascript -e 'set volume input volume 76'")
bar.wait()

-- One click shows the level; two, mute.
local before = #bar.commands
bar.send("widgets.volume", "mouse.clicked", { BUTTON = "left" })
assert(open("widgets.volume") and #bar.commands == before)
bar.send("widgets.volume", "mouse.clicked", { BUTTON = "left" })
assert(bar.last_command().command:find("-t output -m toggle", 1, true))

-- The right button changes the level for the devices, and closes them.
bar.send("widgets.volume", "mouse.clicked", { BUTTON = "right" })
bar.last_command().callback([[output
USB Adapter,output,170,AppleUSB:1,2
all
Line, rear,output,199,AppleHDA:1F,3
USB Adapter,output,170,AppleUSB:1,2
input
all
HyperX SoloCast,input,165,AppleUSB:3
]], 0)
assert(open("widgets.volume") and bar.items["widgets.volume.level"].state.drawing == false)
local function row(i) return bar.items["widgets.volume.menu." .. i].state end
assert(row(1).icon.string == "Output" and row(1).icon.color == "dim")
assert(row(2).icon.string == "Line, rear" and row(2).icon.color == "text")
assert(row(3).icon.string == "Speakers" and row(3).icon.color == "green")
assert(row(3).click_script:find("-t output -i 170", 1, true))
assert(row(4).icon.string == "Input" and row(5).icon.color == "text")
-- A change of level does not take the place of the menu.
audio({ OUTPUT_VOLUME = "30" })
bar.wait()
assert(open("widgets.volume") and bar.items["widgets.volume.level"].state.drawing == false)
bar.send("widgets.volume", "mouse.clicked", { BUTTON = "right" })
assert(not open("widgets.volume"))
print("ok - microphone, volume and devices")
