-- Prueba el indicador sin iniciar una barra ni lanzar procesos de macOS.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
local widget = "/items/front_app"
package.path = config_dir .. "/?.lua;" .. package.path
local app_icons = require("helpers.spaces_util.app_icons")
local test_config = "/tmp/config dir's test"
local original_getenv, original_open = os.getenv, io.open

local function fixture(with_icons)
  local handlers = {}
  local sets, requests, counts, menu = {}, {}, {}, {}
  package.loaded["helpers.popup"] = {
    menu = function()
      return {
        fill = function(_, rows) menu.rows = rows end,
        toggle = function(_, prepare) prepare(function() menu.shown = true end) end,
      }
    end,
  }
  UI = { ITEM_GAP = 5, STACKED_SIZE = 10 }
  SBAR = {
    add = function(kind, name, config)
      assert(kind == "item" and name == "front_app" and config.display == "active")
      return {
        subscribe = function(_, event, handler) handlers[event] = handler end,
        set = function(_, properties) table.insert(sets, properties) end,
      }
    end,
    exec = function(command, callback)
      local list = command:find("list-windows", 1, true) and counts or requests
      table.insert(list, { command = command, callback = callback })
    end,
  }
  os.getenv = function(key)
    if key == "CONFIG_DIR" then return test_config end
    return original_getenv(key)
  end
  dofile(config_dir .. widget .. "/front_app.lua")
  os.getenv = original_getenv

  return {
    sets = sets,
    requests = requests,
    counts = counts,
    menu = menu,
    click = handlers["mouse.clicked"],
    windows_changed = handlers.space_windows_change,
    switch = function(name)
      io.open = function(path, mode)
        assert(path:sub(1, #test_config) == test_config and mode == "rb")
        if with_icons ~= false then
          return original_open(config_dir .. path:sub(#test_config + 1), mode)
        end
      end
      handlers.front_app_switched({ INFO = name })
      io.open = original_open
    end,
    check = function(image, glyph, scale)
      local state = assert(sets[#sets])
      assert(state.icon.width == 26 and state.icon.string == glyph)
      local background = state.icon.background
      assert(background.drawing == (image ~= nil))
      assert(background.image.drawing == (image ~= nil))
      assert(background.image.string == image and background.image.scale == scale)
    end,
  }
end

local tests = {
  { "local PNGs and repeated events", function()
    local f = fixture()
    for _, name in ipairs({ "scrcpy", "qemu-system-x86_64" }) do
      local path = widget .. "/icons/" .. name .. ".png"
      local file = assert(original_open(config_dir .. path, "rb"))
      assert(file:read(8) == "\137PNG\r\n\26\n")
      file:close()

      for _ = 1, 120 do f.switch(name) end
      f.check(test_config .. path, "", 0.4)
    end
    assert(#f.requests == 0 and #f.sets == 2)
  end },
  { "missing local PNG does not reach SketchyBar", function()
    local f = fixture(false)
    f.switch("scrcpy")
    f.check(nil, app_icons.default)
    assert(#f.requests == 0)
  end },
  { "native icon uses a resolved bundle and caches it", function()
    local f = fixture()
    f.switch("Finder")
    f.switch("Finder")
    assert(#f.requests == 1 and #f.sets == 1)
    f.check(nil, assert(app_icons.Finder))
    f.requests[1].callback("com.apple.finder\n", 0)
    f.check("app.com.apple.finder", "", 0.8)

    f.switch("scrcpy")
    f.switch("Finder")
    f.check("app.com.apple.finder", "", 0.8)
    assert(#f.requests == 1)
  end },
  { "unknown app stays on a glyph and does not retry on every switch", function()
    local f = fixture()
    local name = "Unknown app (test)"
    f.switch("scrcpy")
    f.switch(name)
    f.requests[1].callback("-\n", 0)
    f.check(nil, app_icons.default)
    f.switch("qemu-system-x86_64")
    f.switch(name)
    f.check(nil, app_icons.default)
    assert(#f.requests == 1)
  end },
  { "late bundles never replace the icon of another focused app", function()
    local f = fixture()
    f.switch("Finder")
    f.switch("scrcpy")
    f.requests[1].callback("com.apple.finder\n", 0)
    f.check(test_config .. widget .. "/icons/scrcpy.png", "", 0.4)
    f.switch("Finder")
    f.check("app.com.apple.finder", "", 0.8)
    assert(#f.requests == 1)
  end },
  { "windows of the app in front, from two on", function()
    local f = fixture()
    f.switch("Finder")
    f.counts[1].callback("kitty\nFinder\nFinder Helper\nFinder\n", 0)
    local label = f.sets[#f.sets].label
    assert(label.string == 2 and label.drawing == true)
    f.windows_changed()
    f.counts[2].callback("kitty\nFinder\n", 0)
    assert(f.sets[#f.sets].label.drawing == false)

    -- A late answer about the previous app says nothing about this one.
    f.windows_changed()
    f.switch("scrcpy")
    local sets = #f.sets
    f.counts[3].callback("Finder\nFinder\n", 0)
    assert(#f.sets == sets)
  end },
  { "menus of the app", function()
    local f = fixture()
    f.click()
    local menus = "'/tmp/config dir'\\''s test/helpers/menus/bin/menus'"
    assert(f.requests[1].command == menus .. " -l" and not f.menu.shown)
    f.requests[1].callback("kitty\nShell\n :: a window\nHelp\n", 0)
    assert(f.menu.shown and #f.menu.rows == 3)
    assert(f.menu.rows[2].name == "Shell" and f.menu.rows[2].command == menus .. " -s 2")
    assert(f.menu.rows[3].name == "Help" and f.menu.rows[3].command == menus .. " -s 4")

    f.requests[1].callback("", 0)
    assert(#f.menu.rows == 1 and not f.menu.rows[1].command)
    f.requests[1].callback("", 1)
    assert(#f.menu.rows == 1 and f.menu.rows[1].command:find("Privacy_Accessibility", 1, true))
  end },
  { "invalid events, shell quoting and failed lookups", function()
    local f = fixture()
    f.switch(nil)
    f.switch("")
    f.switch(42)
    assert(#f.sets == 0 and #f.requests == 0)

    local name = "Demo's app"
    f.switch(name)
    assert(f.requests[1].command
      == "/usr/bin/osascript -l JavaScript '/tmp/config dir'\\''s test/items/front_app/app-bundle.js' 'Demo'\\''s app' 2>/dev/null")
    local sets = #f.sets
    f.requests[1].callback("com.example.demo\n", 1)
    assert(#f.sets == sets)
    f.check(nil, app_icons.default)
  end },
}

for _, test in ipairs(tests) do
  test[2]()
  print("ok - " .. test[1])
end
