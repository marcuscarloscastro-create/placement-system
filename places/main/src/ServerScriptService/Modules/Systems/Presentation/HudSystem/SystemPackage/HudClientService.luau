--!strict

const Charm = require("@game/ReplicatedStorage/Packages/Charm")

export type PanelName = "Shop" | "Backpack" | "Upgrades" | "Wardrobe" | "Daily" | "Visit" | "Rename"

local Module = {}

-- The egg or kitten id the player has picked in the hotbar or backpack.
const getSelectedItemId, setSelectedItemId = Charm.signal(nil :: string?)
const getOpenPanel, setOpenPanel = Charm.signal(nil :: PanelName?)

Module.getSelectedItemId = getSelectedItemId
Module.getOpenPanel = getOpenPanel

function Module:SelectItem(itemId: string?)
	setSelectedItemId(itemId)
end

function Module:OpenPanel(panel: PanelName?)
	setOpenPanel(panel)
end

function Module:TogglePanel(panel: PanelName)
	setOpenPanel(if getOpenPanel() == panel then nil else panel)
end

return Module
