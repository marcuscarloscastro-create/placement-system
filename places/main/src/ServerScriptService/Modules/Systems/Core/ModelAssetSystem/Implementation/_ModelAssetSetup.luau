--!strict

const CafeTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeTypes")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const ModelAssetServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/ModelAssetSystem/SystemPackage/ModelAssetServerService"
)

--[[
	Model assets that replace the part-built placeholders at runtime, one per
	group, each holding models named like the templates they replace. The
	experience's owner must own them. 0 keeps the placeholders: generated
	models saved with Studio's Save to Roblox lose their textures, so none
	are in use.
]]
const EGG_ASSET_ID = 0
const KITTEN_ASSET_ID = 0
const PROP_ASSET_ID = 0

local Module = {}

local function byName(folder: Instance): { [string]: Model }
	const targets = {}
	for _, child in folder:GetChildren() do
		if child:IsA("Model") then
			targets[child.Name] = child
		end
	end
	return targets
end

function Module:Init()
	ModelAssetServerService:Register(EGG_ASSET_ID, byName(EggTypes.Eggs))
	ModelAssetServerService:Register(KITTEN_ASSET_ID, byName(KittenTypes.Models))

	const propTargets: { [string]: Model } = {
		CatHouse = EggTypes.CatHouse,
		OrderTray = CafeTypes.OrderTray,
	}
	for _, look in CafeTypes.CustomerLooks do
		propTargets[look.Name] = look
	end
	ModelAssetServerService:Register(PROP_ASSET_ID, propTargets)
end

return Module
