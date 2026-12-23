-- The panel of each meter, with the contents of the Debian bar's (CpuPanel.qml,
-- MemoryPanel.qml, GpuPanel.qml and DiskPanel.qml in
-- os/linux/wayland/quickshell/bar) from what macOS tells without root.
local PANEL = require("helpers.panel")
local METERS = require("items.meters.meters")

local WIDTH = 334 -- 84 readings of a graph, about three minutes
local CHAR, GAP = PANEL.CHAR, PANEL.GAP
local cpu, ram, gpu, disk = METERS.cpu, METERS.ram, METERS.gpu, METERS.disk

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
  return string.format(i == 1 and "%d %s" or "%.1f %s", bytes // 1 == bytes and bytes // 1 or bytes, units[i])
end

local function percentage(value)
  return string.format("%3d%%", math.floor(value + 0.5))
end

local function heading(panel, name, value)
  panel:text(0, name, COLORS.text, { bold = true })
  panel:text(WIDTH, value or "", COLORS.dim, { align = "r" })
  panel:next()
end

-- "Used  52% ■■■■■■■■■■■■■■■■ 16.6 GB". `column` is the width of the names in
-- characters; without `cells` the space of the bar stays empty.
local function usage(panel, column, name, percent, cells, value)
  local x = column * CHAR + GAP
  panel:text(0, name)
  panel:text(x, percentage(percent))
  x = x + 4 * CHAR + GAP
  if cells then
    panel:squares(x, percent, cells)
  end
  panel:text(x + 16 * CHAR + GAP, value or "", COLORS.dim)
  panel:next()
end

-- CPU: model, usage over time, total and package temperature, every logical
-- core, the core temperatures and the load averages. The temperatures have
-- their own row: nothing tells which core each sensor belongs to.
local cpu_model, cpu_clock, cpu_count = "CPU", "", 0
local cores = {}
SBAR.exec("sysctl -n machdep.cpu.brand_string hw.logicalcpu hw.cpufrequency", function(result)
  local output = lines(result)
  cpu_model = (output[1] or "CPU"):gsub("%(%a+%)", "")
  cpu_count = tonumber(output[2]) or 0
  -- The base clock: the current one needs root.
  cpu_clock = string.format("%.2f GHz", (tonumber(output[3]) or 0) / 1e9)
end)

cpu.panel = PANEL.new(cpu.graph, "cpu", WIDTH, function(panel)
  heading(panel, cpu_model, cpu_clock)
  panel:graph(cpu.history, 4, 100)
  panel:next(GAP - PANEL.SPACING)

  local total, temperature = cpu.value or 0, cpu.temperature
  panel:text(0, "Total")
  panel:text(5 * CHAR + GAP, percentage(total))
  panel:squares(9 * CHAR + 2 * GAP, total, 33)
  if temperature then
    panel:text(WIDTH, math.floor(temperature + 0.5) .. "°", METERS.level(temperature, 70, 90), { align = "r" })
  end
  panel:next()
  panel:next(GAP - PANEL.SPACING)

  -- Two columns, numbered down each of them, as btop lists the cores.
  local rows, top = math.ceil(cpu_count / 2), panel.y
  for i = 0, cpu_count - 1 do
    local x, value = i // rows * (WIDTH + 24) // 2, (cores.usage or {})[i + 1]
    panel.y = top + i % rows * PANEL.LINE
    panel:text(x, "C" .. i)
    panel:squares(x + 3 * CHAR + GAP, value or 0, 13)
    if value then
      panel:text(x + 16 * CHAR + 2 * GAP, percentage(value))
    end
  end
  panel.y = top + rows * PANEL.LINE + GAP

  if cores.temps then
    panel:text(0, "Cores °C")
    for i, value in ipairs(cores.temps) do
      panel:text((6 + 4 * i) * CHAR, value, METERS.level(value, 70, 90))
    end
    panel:next()
  end
  panel:text(0, cores.load and string.format("Load avg  %.2f  %.2f  %.2f", table.unpack(cores.load)) or "", COLORS.dim)
  panel:next()
end)

function cpu.refresh()
  cpu.panel:draw()
  -- The helper measures the cores for half a second.
  SBAR.exec('"$CONFIG_DIR/helpers/cpu_cores/bin/cpu_cores"', function(result)
    for _, line in ipairs(lines(result)) do
      local key, rest = line:match("^(%a+)(.*)$")
      if key then
        local values = {}
        for number in rest:gmatch("[%d.]+") do
          values[#values + 1] = tonumber(number)
        end
        cores[key] = #values > 0 and values or nil
      end
    end
    cpu.panel:draw()
  end)
end

-- RAM: total, usage over time, cache, available memory and swap.
local ram_total, cache, swap_used, swap_total = 0, 0, 0, 0
SBAR.exec("sysctl -n hw.memsize", function(result)
  ram_total = tonumber(tostring(result):match("%d+")) or 0
end)

ram.panel = PANEL.new(ram.graph, "mem", WIDTH, function(panel)
  local used = ram.value or 0
  heading(panel, "RAM", size(ram_total))
  panel:graph(ram.history, 3, 100)
  panel:next(GAP - PANEL.SPACING)
  usage(panel, 9, "Used", used, 16, size(ram_total * used / 100))
  usage(panel, 9, "Cache", ram_total > 0 and cache / ram_total * 100 or 0, nil, size(cache))
  usage(panel, 9, "Available", 100 - used, nil, size(ram_total * (100 - used) / 100))
  usage(panel, 9, "Swap", swap_total > 0 and swap_used / swap_total * 100 or 0, 16, size(swap_used) .. " / " .. size(swap_total))
end)

function ram.refresh()
  SBAR.exec("vm_stat; sysctl -n vm.swapusage", function(result)
    local text = tostring(result)
    local page = tonumber(text:match("page size of (%d+)")) or 4096
    -- What Activity Monitor calls cached files.
    local files, purgeable = text:match("File%-backed pages:%s+(%d+)"), text:match("Pages purgeable:%s+(%d+)")
    cache = ((tonumber(files) or 0) + (tonumber(purgeable) or 0)) * page
    swap_total = (tonumber(text:match("total = ([%d.]+)M")) or 0) * 1048576
    swap_used = (tonumber(text:match("used = ([%d.]+)M")) or 0) * 1048576
    ram.panel:draw()
  end)
end

-- GPU: model, usage over time, video memory and what the driver reports.
local gpu_model, vram = "GPU", 0
SBAR.exec("/usr/sbin/ioreg -r -d 1 -w 0 -c IOPCIDevice -k 'VRAM,totalMB'", function(result)
  local text = tostring(result)
  gpu_model = text:match('"model" = <"([^"]+)">') or gpu_model
  vram = (tonumber(text:match('"VRAM,totalMB" = (%d+)')) or 0) * 1048576
end)

gpu.panel = PANEL.new(gpu.graph, "gpu", WIDTH, function(panel)
  local function value(key)
    return tonumber(gpu.stats:match('"' .. key .. '"=(%d+)'))
  end
  heading(panel, gpu_model)
  panel:graph(gpu.history, 4, 100)
  panel:next(GAP - PANEL.SPACING)
  usage(panel, 4, "GPU", gpu.value or 0, 16)
  local used = vram - (value("vramFreeBytes") or vram)
  usage(panel, 4, "VRAM", vram > 0 and used / vram * 100 or 0, 16, size(used) .. " / " .. size(vram))

  local function pair(x, name, number, unit, color)
    panel:text(x, name)
    panel:text(x + (x == 0 and 4 or 6) * CHAR + PANEL.MARGIN, number and number .. unit or "--", color)
  end
  local second = 13 * CHAR + 2 * PANEL.MARGIN
  pair(0, "Temp", gpu.temperature, "°C", METERS.level(gpu.temperature or 0, 70, 90))
  pair(second, "Power", value("Total Power%(W%)"), " W")
  panel:next()
  pair(0, "Core", value("Core Clock%(MHz%)"), " MHz")
  pair(second, "Memory", value("Memory Clock%(MHz%)"), " MHz")
  panel:next()
  pair(0, "Fan", value("Fan Speed%(RPM%)"), " RPM")
  panel:next()
end)

function gpu.refresh()
  gpu.panel:draw()
end

-- Disk: the drive under the data volume, its space, and its reads (up) and
-- writes (down) over time.
local INTERVAL = 2 -- seconds between two system_stats events
local media, capacity = "Disk", ""
local reads, writes, last = {}, {}, nil
SBAR.exec(
  "store=$(diskutil info /System/Volumes/Data | awk -F': *' '/APFS Physical Store/ { print $2 }'); "
    .. "diskutil info \"${store%s*}\" | awk -F': *' '/Media Name|Disk Size/ { print $2 }'",
  function(result)
    local output = lines(result)
    media = output[1] or media
    capacity = (output[2] or ""):match("^[%d.]+ %a+") or ""
  end
)

disk.panel = PANEL.new(disk.graph, "disk", WIDTH, function(panel)
  local used, free = disk.used or 0, disk.free or 0
  -- Of the space files can use, as df and the meter count it.
  local total = math.max(1, used + free)
  heading(panel, media .. " /", capacity)
  usage(panel, 4, "Used", used / total * 100, 16, size(used, 1000))
  usage(panel, 4, "Free", free / total * 100, nil, size(free, 1000))
  panel:next(GAP - PANEL.SPACING)
  panel:text(0, "IO")
  panel:text(2 * CHAR + PANEL.MARGIN, "▲ " .. size(reads[#reads] or 0, 1000) .. "/s")
  panel:text(16 * CHAR + 2 * PANEL.MARGIN, "▼ " .. size(writes[#writes] or 0, 1000) .. "/s")
  panel:next()
  panel:graph(reads, 2)
  panel:graph(writes, 2, nil, true)
end)

function disk.refresh()
  disk.panel:draw()
end

-- Always, so the graphs have a past when the panel opens.
disk.usage:subscribe("system_stats", function()
  SBAR.exec("/usr/sbin/ioreg -r -c IOBlockStorageDriver -w 0 -d 2", function(result)
    -- The statistics of a drive come before its name.
    local statistics
    for _, line in ipairs(lines(result)) do
      if line:find('"Statistics"', 1, true) then
        statistics = line
      elseif line:find(media .. " Media", 1, true) then
        break
      end
    end
    local read = tonumber((statistics or ""):match('"Bytes %(Read%)"=(%d+)'))
    local written = tonumber((statistics or ""):match('"Bytes %(Write%)"=(%d+)'))
    -- Two readings with the computer asleep in between give no rate.
    if read and written and last and os.time() - last.time <= INTERVAL + 1 then
      METERS.record(reads, math.max(0, read - last.read) / INTERVAL)
      METERS.record(writes, math.max(0, written - last.written) / INTERVAL)
      disk:changed()
    end
    last = read and written and { read = read, written = written, time = os.time() }
  end)
end)

cpu:on_click("Activity Monitor")
ram:on_click("Activity Monitor")
gpu:on_click("Activity Monitor")
disk:on_click("Disk Utility")
