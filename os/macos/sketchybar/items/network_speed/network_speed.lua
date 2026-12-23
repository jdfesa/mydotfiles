-- Download over upload, in bits per second, from stats_provider (init.lua).
local stack = require("helpers.stack")

local function line(glyph, y)
  return {
    size = UI.STACKED_SIZE,
    y = y,
    icon = {
      string = glyph,
      color = COLORS.green,
      font = { size = UI.STACKED_SIZE },
      padding_right = 2,
    },
  }
end

local speeds = stack.add("netspeed", "left", UI.ITEM_GAP, line("\u{f019}", 6), line("\u{f093}", -6))

local function human(kilobytes)
  local bits = (tonumber(kilobytes) or 0) * 8192
  local text = bits >= 1e9 and string.format("%.0fG", bits / 1e9)
    or bits >= 1e6 and string.format("%.0fM", bits / 1e6)
    or string.format("%.0fk", bits / 1e3)
  -- Fixed width, so the items next to it do not move.
  return string.format("%-4s", text)
end

speeds.bottom:subscribe("system_stats", function(env)
  -- The interface is the one with the default route when the bar started.
  local rx, tx
  for key, value in pairs(env) do
    if key:match("^NETWORK_RX_") then
      rx = value
    elseif key:match("^NETWORK_TX_") then
      tx = value
    end
  end
  speeds:set(
    { string = human(rx), color = COLORS.green },
    { string = human(tx), color = COLORS.green }
  )
end)
