-- Panels and menus below an item, one open at a time. SketchyBar gets no event
-- for a click outside the bar, so an open popup closes with a second click on
-- its item, when one of its entries runs, when another popup opens, or when
-- another app or space takes the focus. It does not close when the pointer
-- leaves the bar: on its way down to the popup, the pointer crosses a gap
-- where it is over neither.
local M = {}
local open

local NAME_WIDTH = 170
local VALUE_WIDTH = 110
M.WIDTH = NAME_WIDTH + VALUE_WIDTH + 20

function M.close()
  if open then
    open.item:set({ popup = { drawing = false } })
    if open.on_close then
      open.on_close()
    end
    open = nil
  end
end

--- Opens the popup of `item`, or closes it if it is the one open.
function M.toggle(item, on_open, on_close)
  local same = open and open.item == item
  M.close()
  if same then
    return
  end
  item:set({ popup = { drawing = true } })
  open = { item = item, on_close = on_close }
  if on_open then
    on_open()
  end
end

--- Styles the popup of `host`. `height` is the height of a row, 20 by default.
function M.attach(host, align, height)
  host:set({
    popup = {
      align = align,
      height = height or 20,
      y_offset = 2,
      background = {
        color = COLORS.popup,
        border_color = COLORS.purple,
        border_width = 1,
        corner_radius = UI.RADIUS,
      },
    },
  })
end

--- A popup row: a name on the left and its value on the right. A row with a
--- shell `command` or a Lua `click` function runs it when clicked and lights
--- up under the pointer, like the Debian menus. SketchyBar itself runs the
--- command, so it does not depend on the Lua event.
function M.row(host, name, props)
  props = props or {}
  local row = SBAR.add("item", name, {
    position = "popup." .. host.name,
    icon = {
      string = props.name or "",
      color = props.color or COLORS.text,
      font = { size = UI.STACKED_SIZE + 1 },
      width = props.value == false and M.WIDTH - 20 or NAME_WIDTH,
      padding_left = 10,
    },
    label = {
      drawing = props.value ~= false,
      string = props.value or "",
      color = props.color or COLORS.text,
      font = { size = UI.STACKED_SIZE + 1 },
      width = VALUE_WIDTH,
      align = "right",
      padding_right = 10,
    },
    background = { color = COLORS.transparent, height = 20, corner_radius = UI.RADIUS - UI.ITEM_GAP },
    click_script = props.command,
  })
  if props.click or props.command then
    row:subscribe("mouse.clicked", function(env)
      M.close()
      if props.click then
        props.click(env)
      end
    end)
    row:subscribe("mouse.entered", function()
      row:set({ background = { color = COLORS.pill } })
    end)
    row:subscribe("mouse.exited", function()
      row:set({ background = { color = COLORS.transparent } })
    end)
  end
  return row
end

--- Runs `refresh` now and every `seconds` until the popup closes; returns the
--- function that stops it.
function M.every(seconds, refresh)
  local running = true
  local function tick()
    if running then
      refresh()
      SBAR.delay(seconds, tick)
    end
  end
  tick()
  return function()
    running = false
  end
end

local watcher = SBAR.add("item", "popup.watcher", { drawing = false })
watcher:subscribe({ "front_app_switched", "space_change", "system_will_sleep" }, M.close)

return M
