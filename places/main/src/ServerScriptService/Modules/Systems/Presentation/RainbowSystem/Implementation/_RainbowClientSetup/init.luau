--!strict

const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const RainbowClientService = require("../SystemPackage/RainbowClientService")

local Module = {}

-- Every kitten of a rainbow rarity gets the rainbow look.
function Module:Init()
	const furs = script.RainbowFurs
	for _, breed in KittenCatalog.Breeds do
		if KittenCatalog.getRarityInfo(breed.Rarity).IsRainbow then
			const model = KittenModels.get(breed.Id)
			if model then
				RainbowClientService:PrepareModel(model, furs)
			end
		end
	end
end

return Module
