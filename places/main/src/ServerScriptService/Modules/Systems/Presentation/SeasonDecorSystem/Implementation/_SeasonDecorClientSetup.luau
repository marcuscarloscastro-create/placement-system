--!strict

const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)
const SeasonDecorClientService = require("../SystemPackage/SeasonDecorClientService")
const SnowDayDecor = require("./SnowDayDecor")

local Module = {}

-- Each event puts up its own decor, named by the event's id, while it is on.
function Module:Init()
	SeasonDecorClientService:RegisterSet("SnowDay", SnowDayDecor.build)
	SeasonDecorClientService:SetActiveSetProvider(function(serverTime)
		const event = EventRules.activeEvent(serverTime)
		return if event then event.Id else nil
	end)
end

return Module
