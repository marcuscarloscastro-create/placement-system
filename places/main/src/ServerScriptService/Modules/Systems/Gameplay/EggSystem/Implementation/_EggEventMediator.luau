--!strict

const EggServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggServerService"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)

local Module = {}

function Module:Init()
	EggServerService:SetEventProvider(function()
		const event = EventRules.activeEvent(os.time())
		return if event then event.Id else nil
	end)
end

return Module
