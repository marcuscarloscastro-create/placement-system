--!strict

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const MusicNetwork = require("./MusicNetwork")

local Module = {}

-- Saves whether the player wants music. Returns false for anything but a boolean.
function Module:SetMuted(player: Player, muted: unknown): boolean
	if typeof(muted) ~= "boolean" then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(data)
		const nextData = table.clone(data)
		nextData.MusicMuted = muted
		return nextData
	end)
end

function Module:Init()
	MusicNetwork.SetMuted.OnServerInvoke = function(player, muted)
		return Module:SetMuted(player, muted)
	end
end

return Module
