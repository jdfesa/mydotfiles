-- Popups below an item, one open at a time. SketchyBar gets no event for a
-- click outside the bar, so an open popup closes with a second click on its
-- item, when one of its entries runs, when another popup opens, or when another
-- app or space takes the focus. It does not close when the pointer leaves the
-- bar: on its way down to the popup, the pointer crosses a gap where it is over
-- neither.
local M = {}
local open

local TEXT_SIZE, CHAR = 12, 7.23 -- Meslo, and the width of its characters
local ROW_HEIGHT, ROW_PADDING = 22, 8

function M.close()
  if open then
    open.item:set({ popup = { drawing = false } })
    if open.on_close then
      open.on_close()
    end
    open = nil
  end
end

--- Opens the popup of `item`, or closes it if it is the one open. A popup that
--- needs time to fill itself gets `prepare`, called with the function that
--- shows it.
function M.toggle(item, prepare, on_close)
  local same = open and open.item == item
  M.close()
  if same then
    return
  end
  local this = { item = item, on_close = on_close }
  open = this
  local function show()
    if open == this then
      item:set({ popup = { drawing = true } })
    end
  end
  if prepare then
    prepare(show)
  else
    show()
  end
end

-- Closes a popup of M.flash two seconds from now, if nothing happens before.
local function close_later()
  local this, turn = open, {}
  this.turn = turn
  SBAR.delay(2, function()
    if open == this and this.turn == turn and not this.held then
      M.close()
    end
  end)
end

--- Opens the popup of `item` for two seconds, unless another one is open. Each
--- call starts the time again.
function M.flash(item)
  if not open then
    M.toggle(item)
    open.timed = true
  end
  if open.item == item and open.timed then
    close_later()
  end
end

--- Keeps a popup of M.flash open while the pointer is over it.
function M.hold(held)
  if open and open.timed then
    open.held = held
    if not held then
      close_later()
    end
  end
end

--- Styles the popup of `host`.
function M.attach(host, align)
  host:set({
    popup = {
      align = align,
      -- The least a row can measure; each row sets its own height.
      height = UI.ITEM_GAP,
      y_offset = UI.ITEM_GAP,
      background = {
        color = COLORS.popup,
        border_color = COLORS.purple,
        border_width = 1,
        corner_radius = UI.RADIUS,
      },
    },
  })
end

-- The first `count` characters, with a mark when there were more.
local function cut(text, count)
  if utf8.len(text) and utf8.len(text) > count then
    return text:sub(1, utf8.offset(text, count) - 1) .. "…"
  end
  return text
end

local Menu = {}
Menu.__index = Menu

--- A menu below `host`, `width` points wide, like the Debian ones (Menu.qml and
--- MenuRow.qml).
function M.menu(host, align, width)
  M.attach(host, align)
  local menu = setmetatable({ host = host, width = width, items = {}, rows = {} }, Menu)
  menu.top = menu:space("top")
  return menu
end

-- An empty row, or a line between two sections.
function Menu:space(name)
  return SBAR.add("item", self.host.name .. ".menu." .. name, {
    position = "popup." .. self.host.name,
    width = self.width,
    icon = { drawing = false },
    label = { drawing = false },
  })
end

function Menu:add_item()
  local index = #self.items + 1
  local item = SBAR.add("item", self.host.name .. ".menu." .. index, {
    position = "popup." .. self.host.name,
    padding_left = UI.ITEM_GAP,
    padding_right = UI.ITEM_GAP,
    icon = { font = { size = TEXT_SIZE }, padding_left = ROW_PADDING },
    label = { font = { size = TEXT_SIZE }, padding_right = ROW_PADDING, align = "right" },
    background = { corner_radius = UI.RADIUS - UI.ITEM_GAP },
  })
  self.items[index] = item

  local function clickable()
    local row = self.rows[index]
    return row and (row.click or row.command) and row
  end
  -- SketchyBar itself runs the command of a row.
  item:subscribe("mouse.clicked", function(env)
    local row = clickable()
    if row then
      if not row.keep_open then
        M.close()
      end
      if row.click then
        row.click(env)
      end
    end
  end)
  item:subscribe("mouse.entered", function()
    if clickable() then
      item:set({ background = { color = COLORS.pill } })
    end
  end)
  item:subscribe("mouse.exited", function()
    if clickable() then
      item:set({ background = { color = COLORS.transparent } })
    end
  end)
end

--- Sets the rows, and another width if there is one. A row is a table with
---   name, value  the text on the left and, dimmed, on the right
---   color        of the name
---   title        a heading: dimmed
---   checked      the choice in use: green
---   command      the shell command, or
---   click        the Lua function that a click runs
---   keep_open    does not close the menu with the click
--- An empty table draws a line between two sections.
function Menu:fill(rows, new_width)
  self.rows = rows
  if new_width and new_width ~= self.width then
    self.width = new_width
    self.top:set({ width = new_width })
    if self.bottom then
      self.bottom:set({ width = new_width })
    end
  end
  if #rows > #self.items or not self.bottom then
    -- The rows go in the order they are added, and this one is the last.
    if self.bottom then
      SBAR.remove(self.bottom.name)
    end
    while #self.items < #rows do
      self:add_item()
    end
    self.bottom = self:space("bottom")
  end

  local width = self.width - 2 * UI.ITEM_GAP
  for i, item in ipairs(self.items) do
    local row = rows[i]
    if not row then
      item:set({ drawing = false })
    elseif not row.name then
      item:set({
        drawing = true,
        icon = { string = "", width = width },
        label = { drawing = false },
        background = { color = COLORS.frame, height = 1 },
        click_script = "",
      })
    else
      local value = row.value and tostring(row.value) or ""
      local value_width = value ~= "" and math.ceil(utf8.len(value) * CHAR) + ROW_PADDING or 0
      item:set({
        drawing = true,
        icon = {
          string = cut(row.name, (width - value_width - 2 * ROW_PADDING) // CHAR),
          color = row.color or row.title and COLORS.dim or row.checked and COLORS.green or COLORS.text,
          width = width - value_width,
        },
        label = {
          drawing = value ~= "",
          string = value,
          color = row.value_color or COLORS.dim,
          width = value_width,
        },
        background = { color = COLORS.transparent, height = ROW_HEIGHT },
        click_script = row.command or "",
      })
    end
  end
end

function Menu:toggle(prepare)
  M.toggle(self.host, prepare)
end

local watcher = SBAR.add("item", "popup.watcher", { drawing = false })
watcher:subscribe({ "front_app_switched", "space_change", "system_will_sleep" }, M.close)

return M
