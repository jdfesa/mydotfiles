-- Sit/stand cycles and timers. The menu and the countdown come with the click
-- behaviour; for now the block shows its icon.
SBAR.add("item", "countdown", {
  icon = { string = "\u{f051b}", padding_left = 2 },
  label = { drawing = false },
  padding_right = UI.ITEM_GAP,
})
