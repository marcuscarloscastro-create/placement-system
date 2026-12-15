--!strict

const ItemTile = require("@game/ServerScriptService/Modules/Interface/Components/ItemTile")
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)

type TileItem = ItemTile.TileItem

local Module = {}

--[[
	A realistic bag: one egg of each rarity, then the first breed of each
	rarity as a kitten, the first `workingCount` of them working. Built from
	the catalog, so renamed entries still show.
]]
function Module.items(count: number, workingCount: number): { TileItem }
	const all: { TileItem } = {}
	for index = 1, #KittenCatalog.Rarities do
		const info = KittenCatalog.getRarityInfo(KittenCatalog.Rarities[index])
		table.insert(all, {
			Id = `egg{index}`,
			Kind = "Egg",
			Name = info.DisplayName,
			Color = info.Color,
		})
	end
	for index, breed in KittenCatalog.Breeds do
		table.insert(all, {
			Id = `kitten{index}`,
			Kind = "Kitten",
			Name = breed.DisplayName,
			Color = KittenCatalog.getRarityInfo(breed.Rarity).Color,
			Badge = if index <= workingCount then "Working" else nil,
		})
	end
	const picked = {}
	for index = 1, math.min(count, #all) do
		table.insert(picked, all[index])
	end
	return picked
end

return Module
