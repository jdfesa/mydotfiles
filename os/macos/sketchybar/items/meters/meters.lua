-- Disk, GPU, RAM and CPU like the reference bar: a framed graph with a letter
-- over the usage. The magenta area is the usage and the blue one, in RAM, the
-- swap. Click: the meter's panel (panels.lua). Right click: Activity Monitor,
-- or Disk Utility for the disk.
local POPUP = require("helpers.popup")

-- Readings kept for the graph of a panel.
local HISTORY = 120

local M = {}

function M.level(value, warning, critical)
  if value >= critical then
    return COLORS.red
  elseif value >= warning then
    return COLORS.yellow
  end
  return COLORS.text
end

function M.record(samples, value)
  table.insert(samples, value)
  if #samples > HISTORY then
    table.remove(samples, 1)
  end
end

-- Items on the right are added from the right edge, so the first meter added
-- is the rightmost one.
local function add_meter(name, letter, width, gap_left, gap_right, with_secondary)
  local meter = { history = {}, unit = "%" }
  meter.graph = SBAR.add("graph", "meter." .. name, width, {
    position = "right",
    padding_left = gap_left,
    padding_right = gap_right,
    graph = { color = COLORS.magenta },
    background = {
      drawing = true,
      color = COLORS.transparent,
      height = UI.BOX_HEIGHT,
      corner_radius = 0,
      border_width = 1,
      border_color = COLORS.frame,
      -- SketchyBar draws a graph 1 pt to the right of its background.
      x_offset = 1,
    },
    icon = { drawing = false },
    label = { drawing = false },
  })

  -- A zero width item does not take space; the negative padding moves it back
  -- over the graph, after the gap on its left.
  local overlay = -(width + gap_left)
  if with_secondary then
    meter.secondary = SBAR.add("graph", "meter." .. name .. ".secondary", width, {
      position = "right",
      width = 0,
      padding_right = overlay,
      graph = { color = COLORS.blue },
      -- As high as the frame; without a background it takes the whole bar.
      background = { drawing = true, color = COLORS.transparent, height = UI.BOX_HEIGHT },
      icon = { drawing = false },
      label = { drawing = false },
    })
  end

  local function text(line, y_offset, icon)
    return SBAR.add("item", "meter." .. name .. "." .. line, {
      position = "right",
      width = 0,
      padding_right = overlay,
      icon = {
        drawing = icon ~= nil,
        string = icon,
        font = { size = UI.STACKED_SIZE },
        -- Narrower than a space, which is as wide as a letter in this font.
        padding_right = 2,
        y_offset = y_offset,
      },
      label = {
        font = { size = UI.STACKED_SIZE },
        padding_right = 2,
        y_offset = y_offset,
      },
    })
  end
  meter.title = text("title", 6, letter)
  meter.usage = text("usage", -6)

  function meter:push(value, secondary)
    value = tonumber(value) or 0
    self.value = value
    M.record(self.history, value)
    self.graph:push({ value / 100 })
    if self.secondary then
      self.secondary:push({ (tonumber(secondary) or 0) / 100 })
    end
    self.usage:set({ label = { string = math.floor(value + 0.5) .. self.unit, color = M.level(value, 50, 85) } })
  end

  --- The value beside the letter: a temperature, or the swap in use.
  function meter:detail(string, color)
    color = color or COLORS.text
    self.title:set({ icon = { color = color }, label = { string = string, color = color } })
  end

  --- Tells the panel, if it is open, that there is a new reading.
  function meter:changed()
    if self.panel and self.panel.open then
      self.refresh()
    end
  end

  -- Each part of the meter takes the clicks on the part it covers.
  function meter:on_click(app)
    for _, item in pairs({ self.graph, self.title, self.usage, self.secondary }) do
      item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
          POPUP.close()
          SBAR.exec("open -a '" .. app .. "'")
        else
          self.panel:toggle(self.refresh)
        end
      end)
    end
  end

  return meter
end

-- The disk meter only holds "D" and two digits, so it is narrower.
M.cpu = add_meter("cpu", "C", 36, UI.ITEM_GAP, UI.ITEM_GAP, false)
M.ram = add_meter("ram", "R", 36, UI.ITEM_GAP, 0, true)
M.gpu = add_meter("gpu", "G", 36, UI.ITEM_GAP, 0, false)
M.disk = add_meter("disk", "D", 24, UI.ITEM_GAP, 0, false)
local cpu, ram, gpu, disk = M.cpu, M.ram, M.gpu, M.disk
disk.unit = ""
-- No value beside its letter, which goes right over the digits.
disk.title:set({ icon = { drawing = false }, label = { string = "D" } })

-- CPU, RAM and swap come from stats_provider (init.lua) every 2 s.
cpu.graph:subscribe("system_stats", function(env)
  cpu:push(env.CPU_USAGE)
  cpu.temperature = tonumber(env.CPU_TEMP)
  if cpu.temperature then
    cpu:detail(math.floor(cpu.temperature + 0.5) .. "°", M.level(cpu.temperature, 70, 90))
  end
  cpu:changed()
  ram:push(env.RAM_USAGE, env.SWP_USAGE)
  ram:detail(math.floor((tonumber(env.SWP_USED) or 0) + 0.5) .. "G")
  ram:changed()
end)

-- The Radeon driver publishes its state in the I/O Registry. Each read restarts
-- its usage count, so the panel shows this one instead of reading again.
local GPU_QUERY = "/usr/sbin/ioreg -r -d 1 -w 0 -c IOAccelerator | grep -o '\"PerformanceStatistics\" = {[^}]*}' | head -1"
gpu.stats = ""
gpu.graph:set({ update_freq = 2, updates = true })
gpu.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec(GPU_QUERY, function(result)
    gpu.stats = tostring(result)
    local usage = tonumber(gpu.stats:match('"Device Utilization %%"=(%d+)'))
    gpu.temperature = tonumber(gpu.stats:match('"Temperature%(C%)"=(%d+)'))
    if usage then
      gpu:push(usage)
    end
    if gpu.temperature then
      gpu:detail(gpu.temperature .. "°", M.level(gpu.temperature, 70, 90))
    end
    gpu:changed()
  end)
end)

-- Only the data volume, where the files are; the system volume is read-only.
disk.graph:set({ update_freq = 60, updates = true })
disk.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec("/bin/df -k /System/Volumes/Data | awk 'NR == 2 { print $5 + 0, $3, $4 }'", function(result)
    local percent, used, free = tostring(result):match("(%d+) (%d+) (%d+)")
    if percent then
      -- It hardly changes between two readings, so the first one fills the graph.
      for _ = 1, disk.value and 1 or 24 do
        disk:push(percent)
      end
      disk.used, disk.free = used * 1024, free * 1024
    end
  end)
end)

return M
