-- Icon of the active app and how many windows it has. Click: its menus, that
-- open where macOS shows them.
local POPUP = require("helpers.popup")

local config_dir = os.getenv("CONFIG_DIR") or os.getenv("HOME") .. "/.config/sketchybar"
local widget_dir = config_dir .. "/items/front_app"
local app_icons = require("helpers.spaces_util.app_icons")

local custom_icons = {
  scrcpy = "scrcpy.png",
  ["qemu-system-x86_64"] = "qemu-system-x86_64.png",
}

local function shell_quote(value)
  return "'" .. value:gsub("'", "'\\''") .. "'"
end

local front_app = SBAR.add("item", "front_app", {
  display = "active",
  icon = { drawing = true, font = "sketchybar-app-font:Regular:16.0" },
  -- The number of windows of the app, below its icon, when it has several.
  label = { drawing = false, font = { size = UI.STACKED_SIZE }, y_offset = -7 },
  padding_right = UI.ITEM_GAP,
  updates = true,
})

local function show_icon(name, source, scale)
  local has_image = source ~= nil
  front_app:set({
    icon = {
      background = {
        image = { string = source, scale = scale, drawing = has_image },
        drawing = has_image,
      },
      string = has_image and "" or app_icons[name] or app_icons.default,
      width = 26,
    },
  })
end

local current_app

local function count_windows()
  local name = current_app
  SBAR.exec("/usr/local/bin/aerospace list-windows --all --format '%{app-name}'", function(result)
    if name ~= current_app then return end
    local count = 0
    for app in tostring(result):gmatch("[^\n]+") do
      if app == name then count = count + 1 end
    end
    front_app:set({ label = { string = count, drawing = count > 1 } })
  end)
end

local bundle_icons = {}
local resolver = "/usr/bin/osascript -l JavaScript " .. shell_quote(widget_dir .. "/app-bundle.js")

front_app:subscribe("front_app_switched", function(env)
  local name = env.INFO
  if type(name) ~= "string" or name == "" or name == current_app then return end
  current_app = name
  count_windows()

  local custom = custom_icons[name]
  if custom then
    local path = widget_dir .. "/icons/" .. custom
    local image = io.open(path, "rb")
    if image then
      image:close()
      show_icon(name, path, 0.4) -- 64 px PNG at 25.6 pt
    else
      show_icon(name)
    end
    return
  end

  local cached = bundle_icons[name]
  if cached then
    show_icon(name, cached, 0.8)
    return
  end

  show_icon(name)
  if cached == false then return end

  -- Cache pending lookups and misses for this configuration run as well.
  bundle_icons[name] = false
  SBAR.exec(resolver .. " " .. shell_quote(name) .. " 2>/dev/null", function(result, exit_code)
    local bundle = exit_code == 0 and type(result) == "string" and result:match("^([%w][%w.%-]*)%s*$")
    if not bundle then return end

    local source = "app." .. bundle
    bundle_icons[name] = source
    if name == current_app then show_icon(name, source, 0.8) end
  end)
end)

front_app:subscribe("space_windows_change", count_windows)

local MENUS = shell_quote(config_dir .. "/helpers/menus/bin/menus")
local menu = POPUP.menu(front_app, "center", 200)

front_app:subscribe("mouse.clicked", function()
  menu:toggle(function(show)
    SBAR.exec(MENUS .. " -l", function(result, exit_code)
      local rows, index = {}, 0
      for name in tostring(result):gmatch("[^\n]+") do
        index = index + 1
        -- Kitty adds the title of its window as one more menu, after a space.
        if not name:find("^ ") then
          rows[#rows + 1] = { name = name, command = MENUS .. " -s " .. index }
        end
      end
      if exit_code ~= 0 then
        rows = { {
          name = "Allow Accessibility…",
          command = "open 'x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility'",
        } }
      elseif #rows == 0 then
        rows = { { name = "No menus", title = true } }
      end
      menu:fill(rows)
      show()
    end)
  end)
end)
