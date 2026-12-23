-- Disk, GPU, RAM and CPU like the reference bar: a framed graph with the name
-- over the usage. The magenta area is the usage; the blue one is the swap in
-- RAM. Click: the meter's panel, like the Debian bar; right click: Activity
-- Monitor, or Disk Utility for the disk.
local POPUP = require("helpers.popup")
local PANEL = require("items.meters.panel")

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
local function add_meter(name, letter, width, gap_left, gap_right, with_secondary)
  local meter = {}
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

  meter.unit = "%"

  function meter:push(value, secondary)
    value = tonumber(value) or 0
    self.graph:push({ value / 100 })
    if self.history then
      self.history:push(value)
      if self.panel.open then
        self.history:draw()
      end
    end
    if self.secondary then
      self.secondary:push({ (tonumber(secondary) or 0) / 100 })
    end
    self.value = value
    self.usage:set({ label = { string = math.floor(value + 0.5) .. self.unit, color = level(value, 50, 85) } })
  end

  --- The value beside the letter: a temperature, or the swap in use.
  function meter:detail(string, color)
    color = color or COLORS.text
    self.title:set({ icon = { color = color }, label = { string = string, color = color } })
  end

  -- Each part of the meter takes the clicks on the part it covers.
  function meter:on_click(app, seconds, refresh)
    for _, item in pairs({ self.graph, self.title, self.usage, self.secondary }) do
      item:subscribe("mouse.clicked", function(env)
        if env.BUTTON == "right" then
          POPUP.close()
          SBAR.exec("open -a '" .. app .. "'")
        else
          self.panel:toggle(seconds, refresh)
        end
      end)
    end
  end

  return meter
end

-- The disk meter only holds "D" and two digits, so it is narrower.
local cpu = add_meter("cpu", "C", 36, UI.ITEM_GAP, UI.ITEM_GAP, false)
local ram = add_meter("ram", "R", 36, UI.ITEM_GAP, 0, true)
local gpu = add_meter("gpu", "G", 36, UI.ITEM_GAP, 0, false)
local disk = add_meter("disk", "D", 24, UI.ITEM_GAP, 0, false)
disk.unit = ""
-- No value beside its letter, which goes right over the digits.
disk.title:set({ icon = { drawing = false }, label = { string = "D" } })

-- CPU, RAM and swap come from stats_provider (init.lua) every 2 s.
cpu.graph:subscribe("system_stats", function(env)
  cpu:push(env.CPU_USAGE)
  local temperature = tonumber(env.CPU_TEMP)
  if temperature then
    cpu.temperature = temperature
    cpu:detail(math.floor(temperature + 0.5) .. "°", level(temperature, 70, 90))
  end
  ram:push(env.RAM_USAGE, env.SWP_USAGE)
  ram:detail(math.floor((tonumber(env.SWP_USED) or 0) + 0.5) .. "G")
end)

-- The Radeon driver publishes its usage and temperature in the I/O Registry.
local GPU_QUERY = "/usr/sbin/ioreg -r -d 1 -w 0 -c IOAccelerator | grep -o '\"PerformanceStatistics\" = {[^}]*}' | head -1"
gpu.graph:set({ update_freq = 2, updates = true })
gpu.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec(GPU_QUERY, function(result)
    result = tostring(result)
    gpu.stats = result
    local usage = tonumber(result:match('"Device Utilization %%"=(%d+)'))
    local temperature = tonumber(result:match('"Temperature%(C%)"=(%d+)'))
    if usage then
      gpu:push(usage)
    end
    if temperature then
      gpu:detail(temperature .. "°", level(temperature, 70, 90))
    end
  end)
end)

-- Only the data volume, where the files are; the system volume is read-only.
disk.graph:set({ update_freq = 60, updates = true })
disk.graph:subscribe({ "routine", "forced" }, function()
  SBAR.exec("/bin/df -k /System/Volumes/Data | awk 'NR == 2 { print $5 + 0 }'", function(result)
    local used = tonumber(tostring(result):match("%d+"))
    if used then
      -- It hardly changes between two readings, so the first one fills the graph.
      for _ = 1, disk.value and 1 or 24 do
        disk:push(used)
      end
    end
  end)
end)

-- Panels, like the Debian bar's -----------------------------------------------

local function lines(text)
  local result = {}
  for line in tostring(text):gmatch("[^\n]+") do
    result[#result + 1] = line
  end
  return result
end

local function size(bytes, base)
  base = base or 1024
  local units, i = { "B", "KB", "MB", "GB", "TB" }, 1
  bytes = tonumber(bytes) or 0
  while bytes >= base and i < #units do
    bytes, i = bytes / base, i + 1
  end
  return string.format(i == 1 and "%d %s" or "%.1f %s", bytes, units[i])
end

-- "2.5 / 8.0 GB": the used part in the unit of the total.
local function pair(used, total)
  local text = size(total)
  local number = tonumber(text:match("^[%d.]+")) or 0
  return string.format("%.1f / %s", number > 0 and used * number / total or used, text)
end

local function cell(name, percent)
  return string.format("%-9s %4s", name, math.floor(percent + 0.5) .. "%")
end

-- CPU: model, usage over time, total with the package temperature, every
-- logical core, the core temperatures and the load averages.
cpu.panel = PANEL.new(cpu.graph, "cpu")
local cpu_model = cpu.panel:text("model", { bold = true, value_width = 64 })
cpu.history = cpu.panel:graph("history", 4, 100)
local cpu_total = cpu.panel:bar("total")
local cpu_cores, cpu_temps, cpu_load = {}, nil, nil

SBAR.exec("sysctl -n machdep.cpu.brand_string hw.logicalcpu hw.cpufrequency", function(result)
  local output = lines(result)
  cpu_model:set({
    icon = { string = (output[1] or ""):gsub("%(%a+%)", "") },
    -- The base clock: the current one needs root on macOS.
    label = { string = string.format("%.2f GHz", (tonumber(output[3]) or 0) / 1e9) },
  })
  -- Two cores per row, numbered down each column, as btop lists them.
  for i = 1, math.ceil((tonumber(output[2]) or 0) / 2) do
    cpu_cores[i] = cpu.panel:text("core." .. i, { value_width = math.floor(PANEL.WIDTH / 2), align = "left" })
  end
  cpu.panel:space("space", 4)
  cpu_temps = cpu.panel:text("temps", { full = true, color = COLORS.dim })
  cpu_load = cpu.panel:text("load", { full = true, color = COLORS.dim })
  cpu.panel:space("end")
end)

local function core(index, usage)
  local filled = math.floor(usage / 10 + 0.5)
  return string.format("C%-3d%s %3d%%", index, string.rep("■", filled) .. string.rep("□", 10 - filled), usage)
end

local function refresh_cpu()
  local temperature = cpu.temperature or 0
  cpu_total:set("Total", cpu.value or 0, math.floor(temperature + 0.5) .. "°", level(temperature, 70, 90))
  SBAR.exec('"$CONFIG_DIR/helpers/cpu_cores/bin/cpu_cores"', function(result)
    local values = {}
    for line in tostring(result):gmatch("[^\n]+") do
      local key, rest = line:match("^(%a+)(.*)$")
      if key then
        values[key] = {}
        for number in rest:gmatch("[%d.]+") do
          table.insert(values[key], tonumber(number))
        end
      end
    end
    local usage, rows = values.usage or {}, #cpu_cores
    for i, row in ipairs(cpu_cores) do
      local left, right = usage[i] or 0, usage[i + rows]
      row:set({
        icon = { string = core(i - 1, left), color = PANEL.gradient(left / 100) },
        label = { string = right and core(i - 1 + rows, right) or "", color = PANEL.gradient((right or 0) / 100) },
      })
    end
    if cpu_temps and values.temps then
      cpu_temps:set({
        icon = {
          string = "Cores °C  " .. table.concat(values.temps, " "),
          color = level(math.max(0, table.unpack(values.temps)), 70, 90),
        },
      })
    end
    if cpu_load and values.load then
      cpu_load:set({ icon = { string = string.format("Load avg  %.2f  %.2f  %.2f", table.unpack(values.load)) } })
    end
  end)
end
cpu:on_click("Activity Monitor", 2, refresh_cpu)

-- Memory: total, usage over time, cache, available memory and swap.
ram.panel = PANEL.new(ram.graph, "mem")
local ram_header = ram.panel:text("total", { name = "RAM", bold = true, value_width = 64 })
ram.history = ram.panel:graph("history", 3, 100)
local ram_used = ram.panel:bar("used")
local ram_cache = ram.panel:text("cache")
local ram_available = ram.panel:text("available")
local ram_swap = ram.panel:bar("swap")
ram.panel:space("end")

local ram_total = 0
SBAR.exec("sysctl -n hw.memsize", function(result)
  ram_total = tonumber(tostring(result):match("%d+")) or 0
  ram_header:set({ label = { string = size(ram_total) } })
end)

local function refresh_ram()
  local used = ram.value or 0
  ram_used:set("Used", used, size(ram_total * used / 100))
  ram_available:set({ icon = { string = cell("Available", 100 - used) }, label = { string = size(ram_total * (100 - used) / 100) } })
  SBAR.exec("vm_stat; sysctl -n vm.swapusage", function(result)
    local text = tostring(result)
    local page = tonumber(text:match("page size of (%d+)")) or 4096
    local function pages(pattern)
      return (tonumber(text:match(pattern .. ":%s+(%d+)")) or 0) * page
    end
    -- What Activity Monitor calls cached files.
    local cache = pages("File%-backed pages") + pages("Pages purgeable")
    ram_cache:set({
      icon = { string = cell("Cache", ram_total > 0 and cache / ram_total * 100 or 0) },
      label = { string = size(cache) },
    })
    local function megabytes(value, unit)
      return (tonumber(value) or 0) * (unit == "G" and 1024 or 1) * 1048576
    end
    local total_value, total_unit, used_value, used_unit = text:match("total = ([%d.]+)(%a)%s+used = ([%d.]+)(%a)")
    local swap_total, swap_used = megabytes(total_value, total_unit), megabytes(used_value, used_unit)
    ram_swap:set("Swap", swap_total > 0 and swap_used / swap_total * 100 or 0, pair(swap_used, swap_total))
  end)
end
ram:on_click("Activity Monitor", 2, refresh_ram)

-- GPU: model, usage over time, usage and video memory bars, and what the
-- Radeon driver reports. It shows the meter's last read, because every read
-- restarts the driver's usage count.
gpu.panel = PANEL.new(gpu.graph, "gpu")
local gpu_model = gpu.panel:text("model", { bold = true, full = true })
gpu.history = gpu.panel:graph("history", 4, 100)
local gpu_usage = gpu.panel:bar("usage")
local gpu_vram = gpu.panel:bar("vram")
local gpu_rows = {}
for _, name in ipairs({ "Temp", "Power", "Core", "Memory", "Fan" }) do
  gpu_rows[name] = gpu.panel:text(name:lower(), { name = name })
end
gpu.panel:space("end")

local vram_total = 0
SBAR.exec("/usr/sbin/ioreg -r -d 1 -w 0 -c IOPCIDevice -k 'VRAM,totalMB'", function(result)
  local text = tostring(result)
  vram_total = (tonumber(text:match('"VRAM,totalMB" = (%d+)')) or 0) * 1048576
  gpu_model:set({ icon = { string = text:match('"model" = <"([^"]+)">') or "GPU" } })
end)

local function refresh_gpu()
  local stats = gpu.stats or ""
  local function value(key)
    return tonumber(stats:match('"' .. key .. '"=(%d+)'))
  end
  local free = value("vramFreeBytes") or vram_total
  local temperature = value("Temperature%(C%)") or 0
  gpu_usage:set("GPU", value("Device Utilization %%") or 0)
  gpu_vram:set("VRAM", vram_total > 0 and (vram_total - free) / vram_total * 100 or 0, pair(vram_total - free, vram_total))
  gpu_rows.Temp:set({ label = { string = temperature .. "°", color = level(temperature, 70, 90) } })
  gpu_rows.Power:set({ label = { string = (value("Total Power%(W%)") or "?") .. " W" } })
  gpu_rows.Core:set({ label = { string = (value("Core Clock%(MHz%)") or "?") .. " MHz" } })
  gpu_rows.Memory:set({ label = { string = (value("Memory Clock%(MHz%)") or "?") .. " MHz" } })
  gpu_rows.Fan:set({ label = { string = (value("Fan Speed%(%%%)") or "?") .. "% " .. (value("Fan Speed%(RPM%)") or "?") .. " RPM" } })
end
gpu:on_click("Activity Monitor", 2, refresh_gpu)

-- Disk: the drive under the data volume, its space, and its reads and writes
-- while the panel is open.
disk.panel = PANEL.new(disk.graph, "disk")
local disk_model = disk.panel:text("model", { bold = true, value_width = 64 })
local disk_used = disk.panel:bar("used")
local disk_free = disk.panel:text("free")
local disk_io = disk.panel:text("io", { full = true })
local disk_read = disk.panel:graph("read", 2)
local disk_write = disk.panel:graph("write", 2, nil, true)
disk.panel:space("end")

local disk_media
SBAR.exec(
  "store=$(diskutil info /System/Volumes/Data | awk -F': *' '/APFS Physical Store/ { print $2 }'); "
    .. "diskutil info \"${store%s*}\" | awk -F': *' '/Media Name|Disk Size/ { print $2 }'",
  function(result)
    local output = lines(result)
    disk_media = output[1]
    disk_model:set({
      icon = { string = output[1] or "Disk" },
      label = { string = (output[2] or ""):match("^[%d.]+ %a+") or "" },
    })
  end
)

local DISK_INTERVAL = 2
local last_io
local function refresh_disk()
  SBAR.exec("/bin/df -k /System/Volumes/Data | awk 'NR == 2 { print $3, $4 }'; /usr/sbin/ioreg -r -c IOBlockStorageDriver -w 0 -d 2", function(result)
    local text = tostring(result)
    local used, free = text:match("^(%d+) (%d+)")
    if used then
      -- Of the space files can use, as df and the meter count it.
      local available = used + free
      disk_used:set("Used", used / available * 100, size(used * 1024, 1000))
      disk_free:set({ icon = { string = cell("Free", free / available * 100) }, label = { string = size(free * 1024, 1000) } })
    end
    -- The statistics come before the media they belong to.
    local statistics
    for line in text:gmatch("[^\n]+") do
      if line:find('"Statistics"', 1, true) then
        statistics = line
      elseif disk_media and line:find(disk_media .. " Media", 1, true) then
        break
      end
    end
    local read = tonumber((statistics or ""):match('"Bytes %(Read%)"=(%d+)'))
    local written = tonumber((statistics or ""):match('"Bytes %(Write%)"=(%d+)'))
    -- A sample from before the panel last closed is no base for a rate.
    if read and written and last_io and os.time() - last_io[3] <= DISK_INTERVAL + 1 then
      local read_rate, write_rate = (read - last_io[1]) / DISK_INTERVAL, (written - last_io[2]) / DISK_INTERVAL
      disk_io:set({ icon = { string = "IO  ▲ " .. size(read_rate, 1000) .. "/s  ▼ " .. size(write_rate, 1000) .. "/s" } })
      disk_read:push(read_rate)
      disk_write:push(write_rate)
      disk_read:draw()
      disk_write:draw()
    end
    last_io = read and { read, written, os.time() }
  end)
end
disk:on_click("Disk Utility", DISK_INTERVAL, refresh_disk)
