-- Two lines of text in the space of one item.
--
-- An item with width 0 takes no space and draws over the next item added on the
-- same side, so the top line is added first and the bottom line holds the space.
-- Both labels get the width of the longer line, computed from the character
-- count: the bar font is about 0.6 em per character.

local M = {}

function M.width(text, size)
  return math.ceil((utf8.len(text) or #text) * size * 0.6) + 1
end

--- @param name string items are named <name>.top and <name>.bottom
--- @param position "left" | "right"
--- @param gap number space after the block, away from the bar edge
--- @param top table properties of the top item, plus size (font) and y
--- @param bottom table properties of the bottom item, plus size (font) and y
function M.add(name, position, gap, top, bottom)
  local align = position == "left" and "left" or "right"
  local stack = { sizes = { top.size, bottom.size } }

  top.position, bottom.position = position, position
  top.width = 0
  if position == "left" then
    bottom.padding_right = gap
  else
    bottom.padding_left = gap
  end
  for _, props in ipairs({ top, bottom }) do
    props.icon = props.icon or { drawing = false }
    props.label = props.label or {}
    props.label.font = { family = FONT.label_font, style = FONT.style_map["Bold"], size = props.size }
    props.label.align = props.label.align or align
    props.y_offset = props.y
    props.size, props.y = nil, nil
  end

  stack.top = SBAR.add("item", name .. ".top", top)
  stack.bottom = SBAR.add("item", name .. ".bottom", bottom)

  -- Each line is a table of label properties, or nil to keep it.
  function stack:set(top_label, bottom_label)
    local top_text = top_label and top_label.string or self.top_text or ""
    local bottom_text = bottom_label and bottom_label.string or self.bottom_text or ""
    self.top_text, self.bottom_text = top_text, bottom_text
    local width = math.max(M.width(top_text, self.sizes[1]), M.width(bottom_text, self.sizes[2]))
    local top_props = top_label or {}
    local bottom_props = bottom_label or {}
    top_props.width, bottom_props.width = width, width
    self.top:set({ label = top_props })
    self.bottom:set({ label = bottom_props })
  end

  return stack
end

return M
