SBAR.add("item", "logo", {
  icon = {
    string = ICONS.apple,
    color = COLORS.green,
  },
  label = { drawing = false },
  padding_right = UI.BLOCK_GAP,
  click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})
