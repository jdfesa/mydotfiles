-- Input device and level over the output device, like the Debian bar.
local stack = require("helpers.stack")

-- SketchyBar starts without the shell PATH.
local SWITCH_AUDIO = "/usr/local/bin/SwitchAudioSource"
local QUERY = SWITCH_AUDIO .. " -c -t input; " .. SWITCH_AUDIO .. " -c -t output; "
  .. "osascript -e 'input volume of (get volume settings)'"

local mic = SBAR.add("item", "mic", {
  icon = { string = "\u{f130}", color = COLORS.blue },
  label = { drawing = false },
  padding_right = UI.GAP,
  update_freq = 5,
})

local devices = stack.add("mic", "left", UI.SMALL_SIZE, UI.BLOCK_GAP, {}, {})

local function update()
  SBAR.exec(QUERY, function(result)
    local input, output, level = tostring(result):match("^([^\n]*)\n([^\n]*)\n([^\n]*)")
    if not input then
      return
    end
    -- macOS has no input mute: level 0 is the muted microphone.
    level = tonumber(level)
    local color = level == 0 and COLORS.red or COLORS.blue
    mic:set({ icon = { string = level == 0 and "\u{f131}" or "\u{f130}", color = color } })
    devices:set(
      { string = input .. "-" .. (level or "?"), color = color },
      { string = AUDIO_OUTPUT_NAMES[output] or output, color = COLORS.text }
    )
  end)
end

mic:subscribe({ "routine", "forced", "system_woke", "volume_change" }, update)
