local config = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
local widget = config .. "/items/log_warning/log_warning.lua"
local open, getenv, date = io.open, os.getenv, os.date
local today = "2026-12-06"

local function fixture(header)
  local requests, draws, routine = {}, {}
  COLORS = { red = 0xfff38ba8, base = 0xff1e1e2e }
  SBAR = {
    add = function(kind, name, props)
      assert(kind == "item" and name == "log_warning")
      assert(props.update_freq == 43200 and props.updates == true)
      assert(props.label.string == "Log Warning" and props.background.color == COLORS.red)
      draws[1] = props.drawing
      return {
        subscribe = function(_, event, callback)
          assert(event == "routine")
          routine = callback
        end,
        set = function(_, update) table.insert(draws, update.drawing) end,
      }
    end,
    exec = function(command, callback)
      assert(command:find("/usr/bin/python3 '/tmp/config dir/items/log_warning/check-logs.py'", 1, true))
      assert(command:find("'/tmp/home'\\''s/Library/Application Support/sketchybar-log-warning.state'", 1, true))
      table.insert(requests, callback)
    end,
  }
  os.getenv = function(key)
    if key == "HOME" then return "/tmp/home's" end
    if key == "CONFIG_DIR" then return "/tmp/config dir" end
    return getenv(key)
  end
  os.date = function(format)
    assert(format == "%Y-%m-%d")
    return today
  end
  io.open = function(path, mode)
    assert(path == "/tmp/home's/Library/Application Support/sketchybar-log-warning.state" and mode == "r")
    if header then
      return { read = function() return header end, close = function() end }
    end
  end
  dofile(widget)
  os.getenv = getenv
  return { requests = requests, draws = draws, routine = routine }
end

local f = fixture(nil)
assert(f.draws[1] == false and #f.requests == 1)
f.routine()
assert(#f.requests == 1)
f.requests[1]("on\n", 0)
assert(f.draws[2] == true)
f.routine()
f.requests[2]("off\n", 0)
assert(f.draws[3] == false)

f = fixture(today .. " 0 1")
assert(f.draws[1] == true and #f.requests == 0)
f.routine()
assert(#f.requests == 0)
today = "2026-12-07"
f.routine()
assert(#f.requests == 1)
f.requests[1]("off\n", 1)
assert(#f.draws == 1 and f.draws[1] == true)

io.open, os.date = open, date
print("ok - startup, 12h routine, execution guard, cached badge and daily limit")
