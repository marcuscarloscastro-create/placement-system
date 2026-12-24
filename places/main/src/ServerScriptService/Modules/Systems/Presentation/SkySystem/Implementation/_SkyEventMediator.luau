--!strict

const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)
const SkyClientService = require("../SystemPackage/SkyClientService")

local Module = {}

-- Snow joins the weather while any event is on. The cafe's server mediator
-- uses the same rule, so the customer boost matches what players see.
function Module:Init()
	SkyClientService:SetSnowProvider(function(serverTime)
		return EventRules.activeEvent(serverTime) ~= nil
	end)
end

return Module
