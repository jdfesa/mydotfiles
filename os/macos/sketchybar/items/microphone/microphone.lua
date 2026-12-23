-- Input device and level over the output device, like the reference bar: the
-- first word of each name, the input on a bigger line. Click on any of them:
-- mute the microphone. Wheel: 5 % per step. Right click: the devices.
local AUDIO = require("helpers.audio")
local stack = require("helpers.stack")

local mic = SBAR.add("item", "mic", {
  -- As wide as the muted glyph, so the bar does not move with each click.
  icon = { string = "\u{f130}", color = COLORS.blue, width = 21, align = "center" },
  label = { drawing = false },
  padding_right = 2,
})

local devices = stack.add("mic", "left", UI.ITEM_GAP,
  { size = UI.SINGLE_SIZE, y = 5, label = { align = "center" } },
  { size = UI.STACKED_SIZE, y = -7, label = { align = "center" } })

local input
input = AUDIO.control("input", mic, { mic, devices.top, devices.bottom }, function()
  input:mute("toggle")
end)

local function first_word(name)
  return name:match("^(%S+)") or name
end

mic:subscribe("audio_change", function(env)
  input:update(env)
  local color = input.muted and COLORS.red or COLORS.blue
  mic:set({ icon = { string = input.muted and "\u{f131}" or "\u{f130}", color = color } })
  devices:set(
    { string = input.name ~= "" and first_word(input.name) .. "-" .. (input.level or "?") or "No input", color = color },
    { string = AUDIO_OUTPUT_NAMES[env.OUTPUT] or first_word(env.OUTPUT), color = COLORS.text }
  )
end)

input:start_muted()
