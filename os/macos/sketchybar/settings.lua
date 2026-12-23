--- @type "macos_native" | "aerospace"
WINDOW_MANAGER = "aerospace"
--- @type "gnix" | "compact" | "flat"
PRESET = "flat"
--- @type "quickshell" | "catppuccin_mocha" | "catppuccin_latte" | "rose_pine" | "tokyo_night"
THEME = "quickshell"

-- CONFIG_DIR is set by SketchyBar, also when it runs a config from another folder.
SBAR_HOME = (os.getenv("CONFIG_DIR") or ((os.getenv("HOME") or "~") .. "/.config/sketchybar")) .. "/"
ITEMS_HOME = SBAR_HOME .. "items/"
HELPERS_HOME = SBAR_HOME .. "helpers/"

PRESET_OPTIONS = {
  gnix = {
    BOREDER_WIDTH = 3,
    HEIGHT = 32,
    Y_OFFSET = 1,
    MARGIN = 5,
    CORNER_RADIUS = 10,
  },
  compact = {
    BOREDER_WIDTH = 0,
    HEIGHT = 27,
    Y_OFFSET = 0,
    MARGIN = 0,
    CORNER_RADIUS = 0,
  },
  -- Full width; the top edge and the sides of the border sit off screen, so
  -- only the bottom line shows, like the reference bar.
  flat = {
    BOREDER_WIDTH = 2,
    HEIGHT = 36,
    Y_OFFSET = -2,
    MARGIN = -2,
    CORNER_RADIUS = 0,
  },
}

-- Sizes of the reference bar, scaled to a 34 pt bar on a 1x display: its text
-- is about 20 % bigger and its boxes a little smaller.
UI = {
  STACKED_SIZE = 10, -- text that shares the height with another line
  SINGLE_SIZE = 13, -- text alone on its line
  ICON_SIZE = 17, -- glyphs
  PADDING = 1,
  ITEM_GAP = 5, -- between two items next to each other
  BOX_HEIGHT = 28, -- framed graphs
  PILL_HEIGHT = 24, -- the status pill and the workspaces
  RADIUS = 9,
}

FONT = {
  icon_font = "MesloLGM Nerd Font",
  label_font = "MesloLGM Nerd Font",
  -- Meslo only has Regular and Bold.
  style_map = {
    ["Regular"] = "Regular",
    ["Semibold"] = "Bold",
    ["Bold"] = "Bold",
    ["Black"] = "Bold",
  },
}

MODULES = {
  -- Left, in this order.
  logo = { enable = true },
  spaces = { enable = true },
  front_app = { enable = true },
  microphone = { enable = true },
  network_speed = { enable = true },
  countdown = { enable = true },
  -- Right, from the right edge.
  clock = { enable = true },
  weather = { enable = true },
  status = { enable = true },
  meters = { enable = true },
  log_warning = { enable = true },
}

SPACES = {
  --- @type "greek_uppercase" | "greek_lowercase" | nil
  ID_STYLE = nil,
  ITEM_PADDING = 12,
}

-- Names for outputs whose hardware name says little: this USB adapter drives
-- a pair of speakers. Same as outputNames in the Debian bar.
AUDIO_OUTPUT_NAMES = { ["Redragon Gaming Headset"] = "Speakers" }

PADDINGS = 3
GROUP_PADDINGS = 5
