--!strict

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)
const SkyRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/SkySystem/SystemPackage/SkyRules"
)

local Module = {}

-- Cozy weather brings more customers to every cafe. Snow is in the weather
-- while an event is on, as it is for the client's sky.
function Module:Init()
	CafeServerService:SetCustomerBoostProvider(function()
		const time = workspace:GetServerTimeNow()
		return SkyRules.getCustomerMultiplier(time, EventRules.activeEvent(time) ~= nil)
	end)
end

return Module
