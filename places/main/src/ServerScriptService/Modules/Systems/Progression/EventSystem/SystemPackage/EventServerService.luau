--!strict

const AnalyticsService = game:GetService("AnalyticsService")
const Players = game:GetService("Players")

const EventCatalog = require("./EventCatalog")
const EventNetwork = require("./EventNetwork")

local Module = {}

-- The events each player has already opened this visit.
const viewed: { [Player]: { [string]: true }? } = {}

--[[
	Logs that a player opened an event's tab, once per event each visit. An
	unknown event is ignored, as is a repeat.
]]
function Module:LogViewed(player: Player, eventId: unknown)
	if typeof(eventId) ~= "string" or not EventCatalog.getEvent(eventId) then
		return
	end
	const seen = viewed[player] or {}
	viewed[player] = seen
	if seen[eventId] then
		return
	end
	seen[eventId] = true
	AnalyticsService:LogCustomEvent(player, `EventViewed_{eventId}`)
end

function Module:Init()
	EventNetwork.Viewed.OnServerEvent:Connect(function(player, eventId)
		Module:LogViewed(player, eventId)
	end)
	Players.PlayerRemoving:Connect(function(player)
		viewed[player] = nil
	end)
end

return Module
