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

-- Names of the Catppuccin themes, for items that still use them.
theme.base = 0xff0a0a0a
theme.mantle = theme.base
theme.crust = theme.base
theme.surface0 = 0xff1e1e1e
theme.surface1 = 0xff2e2e2e
theme.surface2 = theme.frame
theme.grey = theme.dim
theme.overlay0 = theme.dim
theme.subtext0 = theme.dim
theme.subtext1 = theme.dim
theme.lavender = theme.purple
theme.mauve = theme.purple
theme.peach = theme.yellow
theme.maroon = theme.red
theme.flamingo = theme.red
theme.sky = theme.blue
theme.sapphire = theme.blue
theme.teal = theme.green

return theme
