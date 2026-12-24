--!strict

const CosmeticsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticsServerService"
)
const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)

local Module = {}

function Module:Init()
	CosmeticsServerService:SetSaleGate(function(item)
		if not item.EventId then
			return true
		end
		const event = EventCatalog.getEvent(item.EventId)
		return event ~= nil and EventRules.isActive(event, os.time())
	end)
end

return Module
