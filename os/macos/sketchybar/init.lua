require("settings")
SBAR = require("sketchybar")
LOG = require("helpers.debug_info")
COLORS = require("themes.init")
ICONS = require("icons")
GRAPH_UTILS = require("helpers.graph_utils")
SBAR.begin_config()

local preset_conf = PRESET_OPTIONS[PRESET] or PRESET_OPTIONS["gnix"]

SBAR.bar({
  color = COLORS.bar,
  height = preset_conf.HEIGHT,
  border_width = preset_conf.BOREDER_WIDTH,
  border_color = COLORS.frame,
  corner_radius = preset_conf.CORNER_RADIUS,
  blur_radius = 20,
  shadow = { drawing = false },
  sticky = true,
  font_smoothing = true,
  padding_right = UI.MARGIN,
  padding_left = UI.MARGIN,
  y_offset = preset_conf.Y_OFFSET,
  margin = preset_conf.MARGIN,
  notch_width = 200,
})

SBAR.default({
  updates = "when_shown",
  padding_left = 0,
  padding_right = 0,
  icon = {
    font = { family = FONT.icon_font, style = FONT.style_map["Bold"], size = UI.ICON_SIZE },
    color = COLORS.text,
    padding_left = 0,
    padding_right = 0,
  },
  label = {
    font = { family = FONT.label_font, style = FONT.style_map["Bold"], size = UI.TEXT_SIZE },
    color = COLORS.text,
    padding_left = 0,
    padding_right = 0,
    shadow = { drawing = false },
  },
  background = {
    height = UI.BOX_HEIGHT,
    corner_radius = UI.RADIUS,
    border_width = 0,
    image = { corner_radius = UI.RADIUS },
  },
  popup = {
    background = {
      border_width = 1,
      corner_radius = UI.RADIUS,
      border_color = COLORS.frame,
      color = COLORS.popup,
      shadow = { drawing = true },
    },
    blur_radius = 20,
    align = "center",
  },
  slider = {
    background = {
      height = 6,
      corner_radius = 3,
      color = COLORS.pill,
    },
    highlight_color = COLORS.purple,
    knob = {
      string = "􀀁",
      drawing = true,
      color = COLORS.text,
    },
  },
  scroll_texts = true,
})

-- CPU usage and temperature, RAM, swap and the traffic of the interface with the default route, every 2 s.
SBAR.exec(
  "killall stats_provider >/dev/null; iface=$(route -n get default 2>/dev/null | awk '/interface:/ {print $2}'); "
    .. "stats_provider --cpu usage temperature --memory ram_usage swp_usage swp_used --network \"${iface:-en0}\" --interval 2 --no-units",
  function()
    LOG:info("Started stats_provider_rust")
  end
)

require("items")

SBAR.end_config()
SBAR.event_loop()
