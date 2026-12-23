SBAR.add("item", "logo", {
  icon = {
    string = "\u{1008fa}",
    color = COLORS.green,
  },
  label = { drawing = false },
  padding_right = UI.ITEM_GAP,
  click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})
