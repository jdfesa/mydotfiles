-- The default sound devices: their level, their mute and the menu to choose
-- others. audio_watch triggers audio_change with the name, level and mute of the
-- input (INPUT, INPUT_VOLUME, INPUT_MUTED) and of the output (OUTPUT...) at the
-- start and on every change, whoever makes it.
local POPUP = require("helpers.popup")

-- SketchyBar starts without the shell PATH.
local SWITCH = "/usr/local/bin/SwitchAudioSource"
local STEP = 5
local MENU_WIDTH, LEVEL_WIDTH = 260, 220

SBAR.add("event", "audio_change")
-- Once the items exist: nobody would get the first event.
SBAR.delay(0, function()
  SBAR.exec('exec "$CONFIG_DIR/helpers/audio_watch/bin/audio_watch" sketchybar')
end)

local Control = {}
Control.__index = Control

--- @param direction "input" | "output"
--- @param host table the item that holds the popups
--- @param items table[] the items that take the wheel and the clicks
--- @param on_click fun() what a left click does
local function control(direction, host, items, on_click)
  local self = setmetatable({ direction = direction, host = host }, Control)
  self.menu = POPUP.menu(host, "center", MENU_WIDTH)
  self.slider = SBAR.add("slider", host.name .. ".level", LEVEL_WIDTH - 70, {
    position = "popup." .. host.name,
    drawing = false,
    icon = { drawing = false, padding_left = 12 },
    label = { font = { size = 12 }, width = 48, align = "right", padding_right = 6 },
    padding_left = 12,
    slider = { background = { height = 6, corner_radius = 3, color = COLORS.frame } },
    background = { drawing = true, color = COLORS.transparent, height = 24 },
  })
  self.slider:subscribe("mouse.clicked", function(env)
    self:set_level(tonumber(env.PERCENTAGE))
  end)
  self.slider:subscribe("mouse.entered", function()
    POPUP.hold(true)
  end)
  self.slider:subscribe("mouse.exited", function()
    POPUP.hold(false)
  end)

  local function scroll(env)
    if self.level then
      self:set_level(self.level + ((tonumber(env.SCROLL_DELTA) or 0) > 0 and STEP or -STEP))
      self:show_level()
    end
  end
  self.slider:subscribe("mouse.scrolled", scroll)
  for _, item in ipairs(items) do
    item:subscribe("mouse.scrolled", scroll)
    item:subscribe("mouse.clicked", function(env)
      if env.BUTTON == "right" then
        self:toggle_devices()
      else
        on_click()
      end
    end)
  end
  return self
end

--- Reads the state from an audio_change event. True if the level or the mute
--- changed, and not just the device.
function Control:update(env)
  local key = self.direction:upper()
  local name, level, muted = env[key], tonumber(env[key .. "_VOLUME"]), env[key .. "_MUTED"] == "1"
  local changed = name == self.name and (level ~= self.level or muted ~= self.muted)
  self.name, self.level, self.muted = name, level, muted
  local color = muted and COLORS.red or COLORS.blue
  self.slider:set({
    slider = { percentage = level or 0, highlight_color = color },
    label = { string = (level or "--") .. "%", color = color },
  })
  return changed
end

function Control:set_level(level)
  if level then
    -- Two steps of the wheel can come before the first one is done.
    self.level = math.max(0, math.min(100, level))
    SBAR.exec(("osascript -e 'set volume %s volume %d'"):format(self.direction, self.level))
  end
end

--- @param state "mute" | "unmute" | "toggle"
--- shortcut: nothing happens on a device without a mute control; set its level
--- to 0 and back if one of them needs it.
function Control:mute(state)
  SBAR.exec(("%s -t %s -m %s"):format(SWITCH, self.direction, state))
end

--- Mutes the device the first time the bar starts after a boot, which empties
--- /tmp. Reloading the bar keeps the state, or it would cut a call.
function Control:start_muted()
  SBAR.exec(('mark="/tmp/sketchybar_muted_%s_$(id -u)"; [ -e "$mark" ] || { %s -t %s -m mute && touch "$mark"; }')
    :format(self.direction, SWITCH, self.direction))
end

--- Shows the level for a moment, unless the menu is open.
function Control:show_level()
  if not self.choosing then
    self.menu:fill({}, LEVEL_WIDTH)
    self.slider:set({ drawing = true })
    POPUP.flash(self.host)
  end
end

local LIST = ("for t in output input; do echo $t; %s -c -t $t -f cli; echo all; %s -a -t $t -f cli; done"):format(SWITCH, SWITCH)

-- The output of LIST as rows of a menu: "name,output,id,uid" for each device,
-- first the one in use.
local function device_rows(list)
  local rows, current, all = {}, nil, false
  for line in list:gmatch("[^\n]+") do
    local name, direction, id = line:match("^(.-),(%a+put),(%d+),")
    if line == "output" or line == "input" then
      rows[#rows + 1] = { name = line == "output" and "Output" or "Input", title = true }
      current, all = nil, false
    elseif line == "all" then
      all = true
    elseif id and not all then
      current = id
    elseif id then
      rows[#rows + 1] = {
        name = direction == "output" and AUDIO_OUTPUT_NAMES[name] or name,
        checked = id == current,
        command = ("%s -t %s -i %s"):format(SWITCH, direction, id),
      }
    end
  end
  rows[#rows + 1] = {}
  rows[#rows + 1] = { name = "Audio settings…", command = "open 'x-apple.systempreferences:com.apple.Sound-Settings.extension'" }
  return rows
end

function Control:toggle_devices()
  if not self.choosing then
    -- The level may be on show.
    POPUP.close()
  end
  POPUP.toggle(self.host, function(show)
    self.choosing = true
    SBAR.exec(LIST, function(list)
      if self.choosing then
        self.slider:set({ drawing = false })
        self.menu:fill(device_rows(tostring(list)), MENU_WIDTH)
        show()
      end
    end)
  end, function()
    self.choosing = false
  end)
end

return { control = control }
