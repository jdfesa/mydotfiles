-- Prueba el conteo de paquetes de Homebrew y los menús (helpers/popup.lua) sin
-- iniciar una barra ni ejecutar brew.
local config_dir = assert(arg[0]:match("^(.*)/tests/[^/]+$"))
package.path = config_dir .. "/?.lua;" .. package.path

local bar = require("tests.fake_bar")
ICONS = { brew = "B", brew_check = "ok" }

require("items.brew.brew")
local brew = bar.items.brew
local function count(outdated, exit_code)
  bar.send("brew", "brew_update")
  bar.last_command().callback(outdated, exit_code)
end
local function row(i)
  return bar.items["brew.menu." .. i].state
end

-- A failed command says nothing about the packages.
count("", 1)
assert(brew.state.label.string == "!" and brew.state.label.color == "red")
count({ formulae = {}, casks = {} }, 0)
assert(brew.state.label.string == "ok" and brew.state.icon.color == "green")
assert(row(1).icon.string == "Everything is up to date")

local formulae = {}
for i = 1, 19 do
  formulae[i] = { name = "formula" .. i, installed_versions = { "1.0", "1.1" }, current_version = "2.0" }
end
formulae[2].name = 'x"; rm -rf ~; "'
count({ formulae = formulae, casks = { { name = "cask", installed_versions = "3,build", current_version = "4,build" } } }, 0)
assert(brew.state.label.string == 20 and brew.state.icon.color == "yellow")
assert(row(1).icon.string == "20 outdated" and row(1).label.string == "installed → new")
assert(row(2).icon.string == "formula1" and row(2).label.string == "1.1 → 2.0")
assert(row(2).click_script:find("upgrade formula1;", 1, true))
assert(row(3).click_script == "", "a name with shell characters is not a command")
assert(row(17).icon.string == "+5 more" and row(17).click_script == "")
assert(row(18).icon.string == "" and row(18).background.height == 1)
assert(row(19).icon.string == "Upgrade all" and row(19).click_script:find("brew upgrade ;", 1, true))

-- Rows left over from a longer list are hidden, and the ones in use come back.
count({ formulae = {}, casks = { { name = "cask", installed_versions = "3,build", current_version = "4,build" } } }, 0)
assert(row(2).icon.string == "cask" and row(2).label.string == "3 → 4")
assert(row(5).drawing == false and row(4).drawing == true)

-- The left button opens and closes the list; a click on a row closes it too.
bar.send("brew", "mouse.clicked", { BUTTON = "left" })
assert(brew.state.popup.drawing == true)
bar.send("brew.menu.1", "mouse.clicked")
assert(brew.state.popup.drawing == true, "a title is not a button")
bar.send("brew.menu.2", "mouse.clicked")
assert(brew.state.popup.drawing == false)

-- The right button looks for updates in the background.
bar.send("brew", "mouse.clicked", { BUTTON = "right" })
assert(brew.state.label.string == "…" and bar.last_command().command:find("brew update .*&$"))
print("ok - brew count, list and menu")
