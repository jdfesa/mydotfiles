-- Kind of the connection with the default route: cable, Wi-Fi, phone or none.
local ICONS_BY_PORT = {
  Ethernet = "\u{f0200}",
  ["Wi-Fi"] = "\u{f0928}",
  ["iPhone USB"] = "\u{f011c}",
}
local OFFLINE = "\u{f0319}"

-- Prints the hardware port of the default route, such as Ethernet, or nothing.
local QUERY = [[iface=$(/sbin/route -n get default 2>/dev/null | awk '/interface:/ { print $2 }'); ]]
  .. [[[ -n "$iface" ] && /usr/sbin/networksetup -listallhardwareports ]]
  .. [[| awk -v device="$iface" '/^Hardware Port:/ { sub(/^Hardware Port: /, ""); port = $0 } $2 == device { print port }']]

local network = SBAR.add("item", "network", {
  position = "right",
  padding_left = UI.MARGIN,
  icon = { string = OFFLINE, color = COLORS.red },
  label = { drawing = false },
  update_freq = 10,
})

network:subscribe({ "routine", "forced", "system_woke", "wifi_change" }, function()
  SBAR.exec(QUERY, function(result)
    local port = tostring(result):match("^%s*(.-)%s*$")
    if port == "" then
      network:set({ icon = { string = OFFLINE, color = COLORS.red } })
    else
      network:set({ icon = { string = ICONS_BY_PORT[port] or ICONS_BY_PORT.Ethernet, color = COLORS.text } })
    end
  end)
end)
