--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const EventGoalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalServerService"
)

local Module = {}

function Module:Init()
	CafeServerService:SetOrderServedListener(function(owner)
		EventGoalServerService:RecordServed(owner, os.time())
	end)
end

return Module
