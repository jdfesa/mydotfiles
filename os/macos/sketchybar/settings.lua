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
  -- Full width and square, like the Debian bar.
  flat = {
    BOREDER_WIDTH = 0,
    HEIGHT = 34,
    Y_OFFSET = 0,
    MARGIN = 0,
    CORNER_RADIUS = 0,
  },
}

-- Sizes of the Debian bar (os/linux/wayland/quickshell/bar/Theme.qml).
UI = {
  BOX_HEIGHT = 28,
  RADIUS = 9,
  MARGIN = 12,
  BLOCK_GAP = 14,
  GAP = 5,
  SMALL_SIZE = 11,
  TEXT_SIZE = 14,
  ICON_SIZE = 22,
}

FONT = {
  icon_font = "MesloLGM Nerd Font Mono",
  label_font = "MesloLGM Nerd Font Mono",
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

  -- Previous layout, kept off until the redesign is finished.
  menus = { enable = false },
  calendar = { enable = false },
  battery = { enable = false, style = "icon" },
  wifi = { enable = false },
  volume = { enable = false },
  chat = { enable = false },
  brew = { enable = false },
  toggle_stats = { enable = false },
  netspeed = { enable = false },
  cpu = { enable = false },
  mem = { enable = false },
  music = { enable = false },
}

SPACES = {
  --- @type "greek_uppercase" | "greek_lowercase" | nil
  ID_STYLE = nil,
  ITEM_PADDING = 12,
}

MUSIC = {
  CONTROLLER = "media-control",
  ALBUM_ART_SIZE = 1280,
  TITLE_MAX_CHARS = 15,
  DEFAULT_ARTIST = "Various Artists",
  DEFAULT_ALBUM = "No Album",
  DEFAULT_ALBUM_ART_PATH = ITEMS_HOME .. "music/default_albumarts/various_artists_mocha.jpg",
  POPUP_WIDTH = 80,
  POPUP_ITEMS = { shuffle = false, repeating = false },
}

WIFI = { PROXY_APP = "FlClash" }

-- Names for outputs whose hardware name says little: this USB adapter drives
-- a pair of speakers. Same as outputNames in the Debian bar.
AUDIO_OUTPUT_NAMES = { ["Redragon Gaming Headset"] = "Speakers" }

PADDINGS = 3
GROUP_PADDINGS = 5
