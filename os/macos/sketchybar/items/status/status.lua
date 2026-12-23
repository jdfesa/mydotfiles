-- Volume, network, Do Not Disturb and brew updates in one pill, like the Debian
-- bar. Items on the right are added from the right edge.
require("items.brew.brew")
require("items.status.dnd")
require("items.status.network")
require("items.volume.volume")

SBAR.add("bracket", "status", { "widgets.volume", "network", "dnd", "brew" }, {
  background = {
    color = COLORS.pill,
    height = UI.BOX_HEIGHT,
    corner_radius = UI.RADIUS,
  },
})
