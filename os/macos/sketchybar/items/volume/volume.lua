-- The icon of the output level, like the reference bar. Click: the level, for
-- two seconds, as on every change. Double click: mute. Wheel: 5 % per step.
-- Right click: the devices.
local AUDIO = require("helpers.audio")

local DOUBLE_CLICK = 0.35 -- seconds

local volume = SBAR.add("item", "widgets.volume", {
  position = "right",
  padding_left = 7,
  -- Fixed, so the pill does not change with the level. SketchyBar also cuts
  -- the last wave otherwise: it leaves out the space before the glyph.
  icon = { string = ICONS.volume._100, width = 24 },
  label = { drawing = false },
})

local output
local clicked = false
output = AUDIO.control("output", volume, { volume }, function()
  if clicked then
    output:mute("toggle")
    return
  end
  clicked = true
  SBAR.delay(DOUBLE_CLICK, function()
    clicked = false
  end)
  output:show_level()
end)

volume:subscribe("audio_change", function(env)
  local changed = output:update(env)
  local level = output.level or 0
  local icon = ICONS.volume._0
  if output.muted then
    icon = ICONS.volume._0
  elseif level > 60 then
    icon = ICONS.volume._100
  elseif level > 30 then
    icon = ICONS.volume._66
  elseif level > 10 then
    icon = ICONS.volume._33
  elseif level > 0 then
    icon = ICONS.volume._10
  end
  volume:set({ icon = { string = icon, color = output.muted and COLORS.red or COLORS.text } })
  if changed then
    output:show_level()
  end
end)
