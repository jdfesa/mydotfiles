-- Input device and level over the output device, like the reference bar: the
-- first word of each name, the input on a bigger line.
local stack = require("helpers.stack")

-- SketchyBar starts without the shell PATH.
local SWITCH_AUDIO = "/usr/local/bin/SwitchAudioSource"
local QUERY = SWITCH_AUDIO .. " -c -t input; " .. SWITCH_AUDIO .. " -c -t output; "
  .. "osascript -e 'input volume of (get volume settings)'"

local mic = SBAR.add("item", "mic", {
  icon = { string = "\u{f130}", color = COLORS.blue },
  label = { drawing = false },
  padding_right = 2,
  update_freq = 10,
})

local devices = stack.add("mic", "left", UI.ITEM_GAP,
  { size = UI.SINGLE_SIZE, y = 5, label = { align = "center" } },
  { size = UI.STACKED_SIZE, y = -7, label = { align = "center" } })

local function first_word(name)
  return name:match("^(%S+)") or name
end

local function update()
  SBAR.exec(QUERY, function(result)
    local input, output, level = tostring(result):match("^([^\n]*)\n([^\n]*)\n([^\n]*)")
    if not input then
      return
    end
    level = tonumber(level)
    local color = level == 0 and COLORS.red or COLORS.blue
    mic:set({ icon = { string = level == 0 and "\u{f131}" or "\u{f130}", color = color } })
    devices:set(
      { string = first_word(input) .. "-" .. (level or "?"), color = color },
      { string = AUDIO_OUTPUT_NAMES[output] or first_word(output), color = COLORS.text }
    )
  end)
end

mic:subscribe({ "routine", "forced", "system_woke", "volume_change" }, update)
