--!strict

const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const EggServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggServerService"
)

local Module = {}

function Module:Init()
	DataServerService:OnDataLoaded(function(player)
		EggServerService:GrantStarterEgg(player)
	end)
end

return Module
