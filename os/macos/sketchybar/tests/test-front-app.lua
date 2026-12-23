-- Prueba el indicador sin iniciar una barra ni lanzar procesos de macOS.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
local widget = "/items/front_app"
package.path = config_dir .. "/?.lua;" .. package.path
local app_icons = require("helpers.spaces_util.app_icons")
local test_config = "/tmp/config dir's test"
local original_getenv, original_open = os.getenv, io.open

local function fixture(with_icons)
  local switched
  local sets, requests = {}, {}
  UI = { BLOCK_GAP = 14, GAP = 5 }
  SBAR = {
    add = function(kind, name, config)
      assert(kind == "item" and name == "front_app" and config.display == "active")
      assert(config.click_script == "'/tmp/config dir'\\''s test/helpers/sketchymenu/app_menu.sh' toggle")
      return {
        subscribe = function(_, event, handler)
          assert(event == "front_app_switched")
          switched = handler
        end,
        set = function(_, properties) table.insert(sets, properties) end,
      }
    end,
    exec = function(command, callback)
      table.insert(requests, { command = command, callback = callback })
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
    switch = function(name)
      io.open = function(path, mode)
        assert(path:sub(1, #test_config) == test_config and mode == "rb")
        if with_icons ~= false then
          return original_open(config_dir .. path:sub(#test_config + 1), mode)
        end
      end
      switched({ INFO = name })
      io.open = original_open
    end,
    check = function(name, image, glyph, scale)
      local state = assert(sets[#sets])
      assert(state.label.string == name)
      assert(state.icon.width == 30 and state.icon.string == glyph)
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
      f.check(name, test_config .. path, "", 0.4)
    end
    assert(#f.requests == 0 and #f.sets == 2)
  end },
  { "missing local PNG does not reach SketchyBar", function()
    local f = fixture(false)
    f.switch("scrcpy")
    f.check("scrcpy", nil, app_icons.default)
    assert(#f.requests == 0)
  end },
  { "native icon uses a resolved bundle and caches it", function()
    local f = fixture()
    f.switch("Finder")
    f.switch("Finder")
    assert(#f.requests == 1 and #f.sets == 1)
    f.check("Finder", nil, assert(app_icons.Finder))
    f.requests[1].callback("com.apple.finder\n", 0)
    f.check("Finder", "app.com.apple.finder", "", 0.8)

    f.switch("scrcpy")
    f.switch("Finder")
    f.check("Finder", "app.com.apple.finder", "", 0.8)
    assert(#f.requests == 1)
  end },
  { "unknown app stays on a glyph and does not retry on every switch", function()
    local f = fixture()
    local name = "Unknown app (test)"
    f.switch("scrcpy")
    f.switch(name)
    f.requests[1].callback("-\n", 0)
    f.check(name, nil, app_icons.default)
    f.switch("qemu-system-x86_64")
    f.switch(name)
    f.check(name, nil, app_icons.default)
    assert(#f.requests == 1)
  end },
  { "late bundles never replace the icon of another focused app", function()
    local f = fixture()
    f.switch("Finder")
    f.switch("scrcpy")
    f.requests[1].callback("com.apple.finder\n", 0)
    f.check("scrcpy", test_config .. widget .. "/icons/scrcpy.png", "", 0.4)
    f.switch("Finder")
    f.check("Finder", "app.com.apple.finder", "", 0.8)
    assert(#f.requests == 1)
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
    f.check(name, nil, app_icons.default)
  end },
}

for _, test in ipairs(tests) do
  test[2]()
  print("ok - " .. test[1])
end
