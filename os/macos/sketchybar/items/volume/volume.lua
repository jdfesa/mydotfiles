local popup_width = 150

-- Only the icon, by level, like the reference bar.
local volume_icon = SBAR.add("item", "widgets.volume", {
  position = "right",
  padding_left = 7,
  -- Fixed, so the pill does not change with the level. SketchyBar also cuts
  -- the last wave otherwise: it leaves out the space before the glyph.
  icon = { string = ICONS.volume._100, width = 24 },
  label = { drawing = false },
})

local volume_slider = SBAR.add("slider", popup_width, {
  position = "popup." .. volume_icon.name,
  background = { color = COLORS.pill, height = 2, y_offset = -20 },
  click_script = 'osascript -e "set volume output volume $PERCENTAGE"',
})

volume_icon:subscribe("volume_change", function(env)
  local volume = tonumber(env.INFO) or 0
  volume_slider:set({ slider = { percentage = volume } })
  SBAR.exec("osascript -e 'output muted of (get volume settings)'", function(muted)
    muted = muted == true or tostring(muted):match("^true") ~= nil
    local icon = ICONS.volume._0
    if muted then
      icon = ICONS.volume._0
    elseif volume > 60 then
      icon = ICONS.volume._100
    elseif volume > 30 then
      icon = ICONS.volume._66
    elseif volume > 10 then
      icon = ICONS.volume._33
    elseif volume > 0 then
      icon = ICONS.volume._10
    end
    volume_icon:set({ icon = { string = icon, color = muted and COLORS.red or COLORS.text } })
  end)
end)

local function volume_collapse_details()
  local drawing = volume_icon:query().popup.drawing == "on"
  if not drawing then
    return
  end
  volume_icon:set({ popup = { drawing = false } })
  SBAR.remove("/volume.device\\.*/")
end

local current_audio_device = "None"
local function volume_toggle_details(env)
  if env.BUTTON == "right" then
    SBAR.exec("open /System/Library/PreferencePanes/Sound.prefpane")
    return
  end

  local should_draw = volume_icon:query().popup.drawing == "off"
  if should_draw then
    volume_icon:set({ popup = { drawing = true } })
    SBAR.exec("SwitchAudioSource -t output -c", function(result)
      current_audio_device = result:sub(1, -2)
      SBAR.exec("SwitchAudioSource -a -t output", function(available)
        local current = current_audio_device
        local counter = 0

        for device in string.gmatch(available, "[^\r\n]+") do
          local color = COLORS.grey
          if current == device then
            color = COLORS.text
          end
          SBAR.add("item", "volume.device." .. counter, {
            position = "popup." .. volume_icon.name,
            width = popup_width,
            align = "center",
            label = { string = device, color = color },
            click_script = 'SwitchAudioSource -s "'
              .. device
              .. '" && sketchybar --set /volume.device\\.*/ label.color='
              .. COLORS.grey
              .. " --set $NAME label.color="
              .. COLORS.text,
          })
          counter = counter + 1
        end
      end)
    end)
  else
    volume_collapse_details()
  end
end

local function volume_scroll(env)
  local delta = env.INFO.delta
  if not (env.INFO.modifier == "ctrl") then
    delta = delta * 10.0
  end

  SBAR.exec('osascript -e "set volume output volume (output volume of (get volume settings) + ' .. delta .. ')"')
end

volume_icon:subscribe("mouse.clicked", volume_toggle_details)
volume_icon:subscribe("mouse.scrolled", volume_scroll)
