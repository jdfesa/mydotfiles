SBAR.exec("sketchybar --add event brew_update")

local brew = SBAR.add("item", "brew", {
  position = "right",
  padding_left = 6,
  padding_right = 7,
  icon = {
    string = ICONS.brew,
    color = COLORS.text,
    padding_right = 2,
  },
  label = {
    string = "?",
  },
  update_freq = 1800, -- half an hour
  popup = {
    align = "right",
    height = 20,
  },
})

-- popup 中的 header
local brew_details = SBAR.add("item", "brew.details", {
  position = "popup." .. brew.name,
  icon = { drawing = false },
  label = {
    string = "Outdated Brews",
    align = "left",
    color = COLORS.maroon,
  },
  background = {
    corner_radius = 12,
    padding_left = 5,
    padding_right = 10,
  },
})

local rendered_package_count = 0

-- 获取 brew item 数量
local function get_brew_count()
  local result = brew:query()
  if result and result.popup and result.popup.items then
    local count = 0
    for _, item in ipairs(result.popup.items) do
      if item:match("^brew%.package%.") then
        count = count + 1
      end
    end
    return count
  end
  return 0
end

-- 渲染 bar item
-- The icon is colored by count, like the reference bar; a check mark when
-- everything is up to date.
local function render_bar_item(count)
  local color, label = COLORS.text, tostring(count)
  if count == 0 then
    color, label = COLORS.green, ICONS.brew_check
  elseif count >= 60 then
    color = COLORS.red
  elseif count >= 30 then
    color = COLORS.purple
  elseif count >= 10 then
    color = COLORS.yellow
  end
  brew:set({ icon = { color = color }, label = { string = label } })
end

local function render_popup(outdated)
  if rendered_package_count > 0 then
    SBAR.remove("/brew.package\\..*/")
    rendered_package_count = 0
  end

  if outdated and outdated ~= "" then
    local counter = 0
    for package in outdated:gmatch("[^\r\n]+") do
      if package ~= "" then
        SBAR.add("item", "brew.package." .. counter, {
          position = "popup." .. brew.name,
          icon = { drawing = false },
          label = {
            string = package,
            align = "right",
            padding_left = 20,
            color = COLORS.yellow,
          },
        })
        counter = counter + 1
      end
    end
    rendered_package_count = counter
  end
end

local function update(sender)
  local prev_count = get_brew_count()
  -- before checking outdated, run brew update
  SBAR.exec("/bin/zsh -lc '/usr/local/bin/brew update >/dev/null 2>&1 && /usr/local/bin/brew outdated 2>/dev/null'", function(outdated)
    local count = 0
    if outdated and outdated ~= "" then
      for _ in outdated:gmatch("[^\r\n]+") do
        count = count + 1
      end
    end

    render_bar_item(count)
    render_popup(outdated)

    -- 如果数量变化或强制更新，添加动画
    if count ~= prev_count or sender == "forced" then
      SBAR.animate("tanh", 15, function()
        brew:set({ label = { y_offset = 5 } })
        brew:set({ label = { y_offset = 0 } })
      end)
    end
  end)
end

-- 切换 popup
local function toggle_popup(should_draw)
  local count = get_brew_count()
  if count > 0 then
    brew:set({ popup = { drawing = should_draw } })
  else
    brew:set({ popup = { drawing = false } })
  end
end

-- 订阅事件
brew:subscribe("routine", function()
  update("routine")
end)

brew:subscribe("forced", function()
  update("forced")
end)

brew:subscribe("brew_update", function()
  update("brew_update")
end)

brew:subscribe("mouse.entered", function()
  toggle_popup("on")
end)

brew:subscribe("mouse.exited", function()
  toggle_popup("off")
end)

brew:subscribe("mouse.exited.global", function()
  toggle_popup("off")
end)

brew:subscribe("mouse.clicked", function()
  toggle_popup("toggle")
end)

brew_details:subscribe("mouse.clicked", function()
  brew:set({ popup = { drawing = false } })
end)
