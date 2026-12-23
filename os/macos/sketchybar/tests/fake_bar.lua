-- Una barra de mentira para las pruebas: guarda las propiedades de cada ítem, sus
-- eventos y los comandos, sin iniciar SketchyBar ni ejecutar nada.
local M = { items = {}, commands = {}, delays = {} }

UI = { STACKED_SIZE = 10, SINGLE_SIZE = 13, ITEM_GAP = 5, RADIUS = 9 }
FONT = { label_font = "Test", style_map = { Regular = "Regular", Bold = "Bold" } }
-- Cada color es su propio nombre.
COLORS = setmetatable({}, { __index = function(_, name) return name end })

local function merge(into, changes)
  for key, value in pairs(changes) do
    if type(value) == "table" then
      into[key] = merge(type(into[key]) == "table" and into[key] or {}, value)
    else
      into[key] = value
    end
  end
  return into
end

SBAR = {
  -- Un gráfico y un control de nivel llevan su ancho antes de las propiedades.
  add = function(kind, name, width, properties)
    if kind == "event" then
      return
    end
    local item = { name = name, state = merge({}, properties or width or {}), handlers = {} }
    function item:set(changes)
      merge(self.state, changes)
    end
    function item:subscribe(events, handler)
      for _, event in ipairs(type(events) == "table" and events or { events }) do
        self.handlers[event] = handler
      end
    end
    M.items[name] = item
    return item
  end,
  remove = function(name)
    M.items[name] = nil
  end,
  exec = function(command, callback)
    table.insert(M.commands, { command = command, callback = callback })
  end,
  delay = function(seconds, callback)
    table.insert(M.delays, { seconds = seconds, callback = callback })
  end,
}

function M.send(name, event, env)
  M.items[name].handlers[event](env or {})
end

function M.last_command()
  return M.commands[#M.commands]
end

--- Termina las esperas pendientes, en orden.
function M.wait()
  local delays = M.delays
  M.delays = {}
  for _, delay in ipairs(delays) do
    delay.callback()
  end
end

return M
