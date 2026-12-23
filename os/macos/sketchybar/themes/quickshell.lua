-- Same palette as the Debian bar (os/linux/wayland/quickshell/bar/Theme.qml),
-- with the backgrounds and frame of the reference SketchyBar.
local theme = {
  bar = 0xcc0a0a0a,
  bar_border = 0x601f1f1f,
  popup = 0xf20a0a0a,
  pill = 0x603d3d3d,
  pill_border = 0x601f1f1f,
  frame = 0xff525252,
  text = 0xffffffff,
  dim = 0xffb7bfce,
  magenta = 0xfffca6ff,
  red = 0xfff16c75,
  yellow = 0xfff1fc79,
  green = 0xff37f499,
  blue = 0xff04d1f9,
  purple = 0xff987afb,
}

-- Names of the Catppuccin palette, that log_warning, the calendar and the
-- Spaces of macOS use.
theme.base = 0xff0a0a0a
theme.mantle = theme.base
theme.surface1 = 0xff2e2e2e
theme.subtext0 = theme.dim
theme.lavender = theme.purple
theme.mauve = theme.purple

return theme
