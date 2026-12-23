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

local speeds = stack.add("netspeed", "left", UI.ITEM_GAP, line("\u{f0120}", 6), line("\u{f011d}", -6))

local function human(kilobytes)
  local bits = (tonumber(kilobytes) or 0) * 8192
  if bits >= 1e6 then
    return string.format("%.0fM", bits / 1e6)
  elseif bits >= 1e3 then
    return string.format("%.0fk", bits / 1e3)
  end
  return string.format("%db", bits)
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
