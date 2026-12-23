-- Prueba el ícono y el menú de red con conexiones inventadas, sin iniciar una
-- barra ni usar la red.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path
local bar = require("tests.fake_bar")
require("items.network.network")
local network = bar.items.network.state

local function connect(text)
  bar.send("network", "routine")
  bar.last_command().callback(text, 0)
end
local function rows()
  local result = {}
  for i = 1, 30 do
    local item = bar.items["network.menu." .. i]
    if item and item.state.drawing then
      result[item.state.icon.string] = item.state
    end
  end
  return result
end

local cable = "interface=en0\nrouter=192.168.0.1\nport=Ethernet\nmac=00:00:5e:00:53:01\nipv4=192.168.0.2\n"
  .. "link=100baseTX <full-duplex>\ndns=192.168.0.1, 9.9.9.9\n"
connect(cable .. "internet=yes\n")
assert(network.icon.string == "\u{f0200}" and network.icon.color == "text" and network.label.drawing == false)
connect(cable)
assert(network.icon.color == "yellow" and network.label.drawing == true)
connect("")
assert(network.icon.string == "\u{f0319}" and network.icon.color == "red" and network.label.drawing == false)
for port, icon in pairs({ ["Wi-Fi"] = "\u{f0928}", ["iPhone USB"] = "\u{f011c}", SAMSUNG_Android = "\u{f011c}", ["RNDIS/Ethernet Gadget"] = "\u{f011c}" }) do
  connect("interface=en2\nport=" .. port .. "\ninternet=yes\n")
  assert(network.icon.string == icon, port)
end
connect("interface=utun4\ninternet=yes\n")
assert(network.icon.string == "\u{f0582}", "a VPN has no hardware port")

-- The menu waits for the connection, and then for each round trip.
bar.send("network", "mouse.clicked", { BUTTON = "left" })
assert(not network.popup.drawing)
local before = #bar.commands
bar.last_command().callback(cable .. "internet=yes\n", 0)
assert(network.popup.drawing and #bar.commands == before + 2)
for i = before + 1, before + 2 do
  local ping = bar.commands[i]
  ping.callback(ping.command:find("192.168.0.1", 1, true) and "round-trip min/avg/max/stddev = 0.3/0.449/0.6/0.1 ms\n" or "", 2)
end
local shown = rows()
assert(shown.Ethernet.label.string == "Connected" and shown.Ethernet.label.color == "green")
assert(shown.Speed.label.string == "100 Mb/s")
assert(shown.Router.label.string == "0.4 ms" and shown.Internet.label.string == "no reply")
assert(shown.DNS.click_script == "printf %s '192.168.0.1, 9.9.9.9' | pbcopy")
assert(not shown.IPv6, "a value that is missing has no row")
assert(shown["Renew the DHCP lease"].click_script:find("ipconfig set en0 DHCP", 1, true))

-- The speed test keeps the menu open and runs once at a time.
local test
for i = 1, 30 do
  if bar.items["network.menu." .. i].state.icon.string == "Speed test" then test = "network.menu." .. i break end
end
bar.send(test, "mouse.clicked")
local running = #bar.commands
bar.send(test, "mouse.clicked")
assert(#bar.commands == running and network.popup.drawing and rows()["Speed test"].label.string == "running…")
bar.send("network", "speed_test", { UP = "41.300", DOWN = "94.612" })
assert(rows()["Speed test"].label.string == "↓ 95  ↑ 41 Mb/s")
bar.send("network", "speed_test", { UP = "", DOWN = "" })
assert(rows()["Speed test"].label.string == "failed")

-- Other speeds of a cable.
for link, speed in pairs({ ["1000baseT <full-duplex>"] = "1000 Mb/s", ["2500Base-T"] = "2500 Mb/s", ["10Gbase-T"] = "10 Gb/s" }) do
  connect("interface=en0\nport=Ethernet\nlink=" .. link .. "\n")
  bar.send("network", "mouse.clicked", { BUTTON = "left" })
  if not network.popup.drawing then bar.send("network", "mouse.clicked", { BUTTON = "left" }) end
  bar.last_command().callback("interface=en0\nport=Ethernet\nlink=" .. link .. "\n", 0)
  assert(rows().Speed.label.string == speed, link)
end
print("ok - network icon and menu")
