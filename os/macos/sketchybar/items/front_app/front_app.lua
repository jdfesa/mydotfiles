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
  -- Only the icon, like the Debian bar; the label keeps the name for queries.
  label = { drawing = false },
  padding_left = UI.BLOCK_GAP - UI.GAP,
  padding_right = UI.BLOCK_GAP,
  updates = true,
  click_script = shell_quote(config_dir .. "/helpers/sketchymenu/app_menu.sh") .. " toggle",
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
      width = 30,
    },
    label = { string = name },
  })
end

local current_app
local bundle_icons = {}
local resolver = "/usr/bin/osascript -l JavaScript " .. shell_quote(widget_dir .. "/app-bundle.js")

front_app:subscribe("front_app_switched", function(env)
  local name = env.INFO
  if type(name) ~= "string" or name == "" or name == current_app then return end
  current_app = name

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
