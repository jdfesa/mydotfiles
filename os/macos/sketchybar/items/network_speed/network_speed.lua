-- Download over upload, in bits per second, from stats_provider (init.lua).
local stack = require("helpers.stack")

local DOWN, UP = "\u{f0120}", "\u{f011d}"

local speeds = stack.add("netspeed", "left", UI.SMALL_SIZE + 1, UI.BLOCK_GAP, {}, {})

-- Fixed width, so the blocks next to it do not move.
local function human(kilobytes)
  local bits = (tonumber(kilobytes) or 0) * 8192
  local unit, size = "k", 1e3
  if bits >= 1e9 then
    unit, size = "G", 1e9
  elseif bits >= 1e6 then
    unit, size = "M", 1e6
  end
  return string.format("%-4s", math.floor(bits / size + 0.5) .. unit)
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
    { string = DOWN .. " " .. human(rx), color = COLORS.green },
    { string = UP .. " " .. human(tx), color = COLORS.green }
  )
end)
