local window_manager
if WINDOW_MANAGER == "aerospace" then
  window_manager = require("items.spaces.window_managers.aerospace")
else
  window_manager = require("items.spaces.window_managers.macos_native")
end

window_manager:init()
window_manager:start_watcher()
