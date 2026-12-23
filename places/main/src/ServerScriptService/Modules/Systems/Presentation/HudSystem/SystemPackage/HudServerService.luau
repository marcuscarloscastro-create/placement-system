--!strict

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const HotbarRules = require("./HotbarRules")
const HudNetwork = require("./HudNetwork")

local Module = {}

--[[
	Saves which eggs and kittens the player pinned to the hotbar, in slot
	order. Returns false, saving nothing, for a list that isn't up to
	nine different items the player owns.
]]
function Module:SetHotbar(player: Player, itemIds: unknown): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return false
	end
	const pins = HotbarRules.sanitize(itemIds, function(id)
		return data.Eggs[id] ~= nil or data.Kittens[id] ~= nil
	end)
	if not pins then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Hotbar = pins
		return nextData
	end)
end

function Module:Init()
	HudNetwork.SetHotbar.OnServerInvoke = function(player, itemIds)
		return Module:SetHotbar(player, itemIds)
	end
end

return Module
