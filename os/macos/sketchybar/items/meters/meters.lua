-- Disk, GPU, RAM and CPU like the Debian bar: a framed graph of the last minute
-- with the name over the usage. The purple area is the usage; the blue one is
-- the swap in RAM.

local GRAPH_WIDTH = 44

local function level(value, warning, critical)
  if value >= critical then
    return COLORS.red
  elseif value >= warning then
    return COLORS.yellow
  end
  return COLORS.text
end

-- Items on the right are added from the right edge, so the first meter added
-- is the rightmost one.
local function add_meter(name, gap_left, gap_right, with_secondary)
  local meter = {}
  meter.graph = SBAR.add("graph", "meter." .. name, GRAPH_WIDTH, {
    position = "right",
    padding_left = gap_left,
    padding_right = gap_right,
    graph = { color = COLORS.purple, fill_color = COLORS.with_alpha(COLORS.purple, 0.3), line_width = 1 },
    background = {
      drawing = true,
      color = COLORS.transparent,
      height = UI.BOX_HEIGHT,
      corner_radius = 0,
      border_width = 1,
      border_color = COLORS.frame,
    },
    icon = { drawing = false },
    label = { drawing = false },
  })

  -- A zero width item does not take space; the negative padding moves it back
  -- over the graph, after the gap on its left.
  local overlay = -(GRAPH_WIDTH + gap_left)
  if with_secondary then
    meter.secondary = SBAR.add("graph", "meter." .. name .. ".secondary", GRAPH_WIDTH, {
      position = "right",
      width = 0,
      padding_right = overlay,
      graph = { color = COLORS.blue, fill_color = COLORS.with_alpha(COLORS.blue, 0.3), line_width = 1 },
      icon = { drawing = false },
      label = { drawing = false },
    })
  end

  local function text(line, y_offset)
    return SBAR.add("item", "meter." .. name .. "." .. line, {
      position = "right",
      width = 0,
      padding_right = overlay,
      icon = { drawing = false },
      label = {
        font = { size = UI.SMALL_SIZE },
        width = GRAPH_WIDTH,
        align = "right",
        padding_right = 3,
        y_offset = y_offset,
      },
    })
  end
  meter.title = text("title", UI.SMALL_SIZE / 2 + 1)
  meter.usage = text("usage", -(UI.SMALL_SIZE / 2 + 1))

  function meter:push(value, secondary)
    value = tonumber(value) or 0
    self.graph:push({ value / 100 })
    if self.secondary then
      self.secondary:push({ (tonumber(secondary) or 0) / 100 })
    end
    self.usage:set({ label = { string = math.floor(value + 0.5) .. "%", color = level(value, 50, 85) } })
  end

  function meter:title_text(string, color)
    self.title:set({ label = { string = string, color = color or COLORS.text } })
  end

  return meter
end

local cpu = add_meter("cpu", UI.GAP, UI.BLOCK_GAP, false)
local ram = add_meter("ram", UI.GAP, 0, true)
local gpu = add_meter("gpu", UI.GAP, 0, false)
local disk = add_meter("disk", UI.BLOCK_GAP, 0, false)
disk:title_text("D")
cpu:title_text("C")
gpu:title_text("G")
ram:title_text("R")

-- CPU, RAM and swap come from stats_provider (init.lua) every 2 s.
cpu.graph:subscribe("system_stats", function(env)
  cpu:push(env.CPU_USAGE)
  local temperature = tonumber(env.CPU_TEMP)
  if temperature then
    cpu:title_text("C " .. math.floor(temperature + 0.5) .. "°", level(temperature, 70, 85))
  end
  ram:push(env.RAM_USAGE, env.SWP_USAGE)
  ram:title_text("R " .. math.floor((tonumber(env.SWP_USED) or 0) + 0.5) .. "G")
end)

-- The Radeon driver publishes its usage and temperature in the I/O Registry.
local GPU_QUERY = "/usr/sbin/ioreg -r -d 1 -w 0 -c IOAccelerator | grep -o '\"PerformanceStatistics\" = {[^}]*}' | head -1"
gpu.graph:set({ update_freq = 2, updates = true })
gpu.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec(GPU_QUERY, function(result)
    result = tostring(result)
    local usage = tonumber(result:match('"Device Utilization %%"=(%d+)'))
    local temperature = tonumber(result:match('"Temperature%(C%)"=(%d+)'))
    if usage then
      gpu:push(usage)
    end
    if temperature then
      gpu:title_text("G " .. temperature .. "°", level(temperature, 70, 85))
    end
  end)
end)

-- Only the data volume, where the files are; the system volume is read-only.
disk.graph:set({ update_freq = 60, updates = true })
disk.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec("/bin/df -k /System/Volumes/Data | awk 'NR == 2 { print $5 + 0 }'", function(result)
    local used = tonumber(tostring(result):match("%d+"))
    if used then
      disk:push(used)
    end
  end)
end)
