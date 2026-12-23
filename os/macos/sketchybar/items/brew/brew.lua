-- Outdated Homebrew packages, with the icon colored by how many there are, like
-- the reference bar. Click: the list, where a click on a package upgrades it.
-- Right click: look for updates now.
local POPUP = require("helpers.popup")

local BREW = "/usr/local/bin/brew"
local ROWS = 15 -- packages in the list; the rest are counted
local UPDATE_EVERY = 1800 -- half an hour

-- Also for a shell: sketchybar --trigger brew_update
SBAR.add("event", "brew_update")

local brew = SBAR.add("item", "brew", {
  position = "right",
  padding_left = 6,
  padding_right = 7,
  icon = { string = ICONS.brew, padding_right = 2 },
  label = { string = "?" },
  update_freq = UPDATE_EVERY,
})
local menu = POPUP.menu(brew, "right", 400)

-- In a Kitty tab, to see it work and answer it. The count follows.
local function upgrade(package)
  return ('"$CONFIG_DIR/helpers/kitty_run.sh" sh -c "%s upgrade %s; /usr/local/bin/sketchybar --trigger brew_update"')
    :format(BREW, package or "")
end

local function version(value)
  value = type(value) == "table" and value[#value] or value
  -- Casks add a build after a comma.
  value = tostring(value or "?"):gsub(",.*", "")
  return #value > 14 and value:sub(1, 13) .. "…" or value
end

local function show(outdated)
  local packages = {}
  for _, group in ipairs({ outdated.formulae or {}, outdated.casks or {} }) do
    for _, package in ipairs(group) do
      packages[#packages + 1] = package
    end
  end
  local count = #packages

  local color = COLORS.text
  if count == 0 then
    color = COLORS.green
  elseif count >= 60 then
    color = COLORS.red
  elseif count >= 30 then
    color = COLORS.purple
  elseif count >= 10 then
    color = COLORS.yellow
  end
  brew:set({ icon = { color = color }, label = { string = count == 0 and ICONS.brew_check or count, color = COLORS.text } })

  if count == 0 then
    menu:fill({ { name = "Everything is up to date", title = true } })
    return
  end
  local rows = { { name = count .. " outdated", value = "installed → new", title = true } }
  for i = 1, math.min(count, ROWS) do
    local package = packages[i]
    local name = tostring(package.name)
    rows[#rows + 1] = {
      name = name,
      value = version(package.installed_versions) .. " → " .. version(package.current_version),
      -- The name goes to a shell.
      command = name:match("^[%w@+%-._/]+$") and upgrade(name) or nil,
    }
  end
  if count > ROWS then
    rows[#rows + 1] = { name = "+" .. count - ROWS .. " more", title = true }
  end
  rows[#rows + 1] = {}
  rows[#rows + 1] = { name = "Upgrade all", checked = true, command = upgrade() }
  menu:fill(rows)
end

-- SbarLua ignores the end of its processes and what they run inherits that, but
-- Homebrew needs the result of the programs it calls. zsh sets it back.
local function in_zsh(command)
  return "/bin/zsh -c '" .. command .. "'"
end

local function count()
  SBAR.exec(in_zsh("HOMEBREW_NO_AUTO_UPDATE=1 " .. BREW .. " outdated --json=v2 2>/dev/null"), function(outdated, exit_code)
    if exit_code == 0 and type(outdated) == "table" then
      show(outdated)
    else
      brew:set({ icon = { color = COLORS.text }, label = { string = "!", color = COLORS.red } })
      menu:fill({ { name = "brew outdated failed", title = true } })
    end
  end)
end

-- Homebrew gets the new versions in the background and tells the bar at the
-- end: SBAR.exec stops a command after a minute, and this one can take longer.
local function look_for_updates()
  SBAR.exec(in_zsh(BREW .. " update >/dev/null 2>&1; sketchybar --trigger brew_update") .. " &")
end

brew:subscribe("brew_update", count)
brew:subscribe("forced", function()
  count()
  look_for_updates()
end)
brew:subscribe("routine", look_for_updates)

brew:subscribe("mouse.clicked", function(env)
  if env.BUTTON == "right" then
    POPUP.close()
    brew:set({ label = { string = "…", color = COLORS.text } })
    look_for_updates()
  else
    menu:toggle()
  end
end)
