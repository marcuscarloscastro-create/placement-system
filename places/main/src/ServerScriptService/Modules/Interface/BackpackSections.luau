--!strict

const ItemTile = require("@game/ServerScriptService/Modules/Interface/Components/ItemTile")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const Theme = require("@game/ServerScriptService/Modules/Interface/Theme")

type TileItem = ItemTile.TileItem

export type Section = {
	Key: string,
	Title: string,
	Color: Color3,
	Items: { TileItem },
}

local Module = {}

--[[
	Sorts the bag into sections: the eggs first, then the kittens of each
	rarity from the rarest down. A section with nothing in it is left out, and
	items keep their order within one.
]]
function Module.build(items: { TileItem }): { Section }
	const eggs: Section = { Key = "Eggs", Title = "Eggs", Color = Theme.Coin, Items = {} }
	const byRarity: { [string]: Section } = {}
	for index = 1, #KittenCatalog.Rarities do
		const rarity: KittenTypes.Rarity = KittenCatalog.Rarities[index]
		const info = KittenCatalog.getRarityInfo(rarity)
		byRarity[rarity] =
			{ Key = rarity, Title = info.DisplayName, Color = info.Color, Items = {} }
	end
	for _, item in items do
		const section = if item.Rarity then byRarity[item.Rarity] else nil
		table.insert((section or eggs).Items, item)
	end

	const sections = {}
	if #eggs.Items > 0 then
		table.insert(sections, eggs)
	end
	for index = #KittenCatalog.Rarities, 1, -1 do
		const section = byRarity[KittenCatalog.Rarities[index]]
		if #section.Items > 0 then
			table.insert(sections, section)
		end
	end
	return sections
end

return Module
