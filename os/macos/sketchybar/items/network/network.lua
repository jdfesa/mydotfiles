-- Kind of the connection with the default route: cable, Wi-Fi, phone, VPN or
-- none; yellow with a "!" without internet. Click: its details, where a click
-- copies a value. Right click: network settings.
local POPUP = require("helpers.popup")

local CONNECTION = '"$CONFIG_DIR/items/network/connection.sh"'
local KITTY = '"$CONFIG_DIR/helpers/kitty_run.sh" sh -c '
local SETTINGS = "open 'x-apple.systempreferences:com.apple.Network-Settings.extension'"

-- By name of the hardware port, the first that matches.
local KINDS = {
  { "Wi%-Fi", "Wi-Fi", "\u{f0928}" },
  { "iPhone", "Phone (USB)", "\u{f011c}" },
  { "Android", "Phone (USB)", "\u{f011c}" },
  { "RNDIS", "Phone (USB)", "\u{f011c}" },
  { "", "Ethernet", "\u{f0200}" },
}
local OFFLINE = "\u{f0319}"

local network = SBAR.add("item", "network", {
  position = "right",
  padding_left = 6,
  icon = { string = OFFLINE, color = COLORS.red },
  label = { drawing = false, string = "!", color = COLORS.yellow },
  update_freq = 30,
})
local menu = POPUP.menu(network, "center", 350)

local connection = {}
local latency = {}
local speed = "click to run"

local function kind()
  -- A VPN has no hardware port.
  if not connection.port then
    return "VPN", "\u{f0582}"
  end
  for _, entry in ipairs(KINDS) do
    if connection.port:find(entry[1]) then
      return entry[2], entry[3]
    end
  end
end

-- "100baseTX <full-duplex>" as "100 Mb/s".
local function link_speed()
  local number, giga = (connection.link or ""):match("^([%d.]+)(G?)[Bb]ase")
  return number and number .. (giga == "G" and " Gb/s" or " Mb/s")
end

local measure_speed

local function show_menu()
  if not connection.interface then
    menu:fill({ { name = "Not connected", title = true }, {}, { name = "Network settings…", command = SETTINGS } })
    return
  end
  local online = connection.internet == "yes"
  local rows = {
    {
      name = kind(),
      value = online and "Connected" or "No internet",
      value_color = online and COLORS.green or COLORS.yellow,
    },
    {},
  }
  local function detail(name, value)
    if value and value ~= "" then
      rows[#rows + 1] = {
        name = name,
        value = value,
        color = COLORS.dim,
        value_color = COLORS.text,
        command = value:match("^[%w.:, /-]+$") and ("printf %%s '%s' | pbcopy"):format(value),
      }
    end
  end
  detail("Speed", link_speed())
  detail("Router", latency.router)
  detail("Internet", latency.internet)
  detail("IPv4", connection.ipv4)
  detail("Gateway", connection.router)
  detail("DNS", connection.dns)
  detail("IPv6", connection.ipv6)
  detail("Interface", connection.interface)
  detail("MAC", connection.mac)
  rows[#rows + 1] = {}
  rows[#rows + 1] = { name = "Speed test", value = speed, keep_open = true, click = measure_speed }
  rows[#rows + 1] = {
    name = "Flush the DNS cache",
    command = KITTY .. "'sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder && echo Done'",
  }
  rows[#rows + 1] = {
    name = "Renew the DHCP lease",
    command = KITTY .. "'sudo ipconfig set " .. connection.interface .. " DHCP && echo Done'",
  }
  rows[#rows + 1] = { name = "Network settings…", command = SETTINGS }
  menu:fill(rows)
end

-- networkQuality comes with macOS and takes half a minute or more. It runs in
-- the background, because SbarLua stops a command after one minute.
SBAR.add("event", "speed_test")
function measure_speed()
  if speed == "running…" then
    return
  end
  speed = "running…"
  show_menu()
  SBAR.exec([[(/usr/bin/networkQuality 2>/dev/null | awk '
    /^Uplink capacity/ { up = $3 }
    /^Downlink capacity/ { down = $3 }
    END { system("sketchybar --trigger speed_test UP=" up " DOWN=" down) }') &]])
end
network:subscribe("speed_test", function(env)
  local up, down = tonumber(env.UP), tonumber(env.DOWN)
  speed = up and down and string.format("↓ %.0f  ↑ %.0f Mb/s", down, up) or "failed"
  show_menu()
end)

-- The round trip to the router and to Cloudflare's 1.1.1.1.
local function measure_latency()
  for name, host in pairs({ router = connection.router, internet = "1.1.1.1" }) do
    latency[name] = "…"
    SBAR.exec("/sbin/ping -c 3 -i 0.2 -t 2 -q '" .. host .. "' 2>/dev/null", function(result)
      local average = tostring(result):match("= [%d.]+/([%d.]+)/")
      latency[name] = average and string.format("%.1f ms", average) or "no reply"
      show_menu()
    end)
  end
end

local function update(after)
  SBAR.exec(CONNECTION, function(result)
    connection = {}
    for key, value in tostring(result):gmatch("(%w+)=([^\n]*)") do
      connection[key] = value
    end
    local _, icon = "", OFFLINE
    if connection.interface then
      _, icon = kind()
    end
    local online = connection.internet == "yes"
    network:set({
      icon = { string = icon, color = not connection.interface and COLORS.red or online and COLORS.text or COLORS.yellow },
      label = { drawing = connection.interface ~= nil and not online },
    })
    if after then
      after()
    end
  end)
end
network:subscribe({ "routine", "forced", "system_woke", "wifi_change" }, function()
  update()
end)

network:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    POPUP.close()
    SBAR.exec(SETTINGS)
    return
  end
  menu:toggle(function(show)
    update(function()
      if connection.interface then
        measure_latency()
      end
      show_menu()
      show()
    end)
  end)
end)
