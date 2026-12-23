--!strict

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const MonetizationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationServerService"
)

local Module = {}

function Module:Init()
	-- Gamepasses are checked at join, since they can be bought outside the game.
	DataServerService:OnDataLoaded(function(player)
		MonetizationServerService:ApplyGamePasses(player)
	end)
end

return Module
