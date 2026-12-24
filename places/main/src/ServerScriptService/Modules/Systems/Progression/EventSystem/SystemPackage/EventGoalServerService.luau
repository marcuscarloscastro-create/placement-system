--!strict

const AnalyticsService = game:GetService("AnalyticsService")

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")

const EventGoalCatalog = require("./EventGoalCatalog")
const EventNetwork = require("./EventNetwork")
const EventRules = require("./EventRules")

local Module = {}

local function eggCount(eggs: { [string]: unknown }): number
	local count = 0
	for _ in eggs do
		count += 1
	end
	return count
end

--[[
	Counts one customer served in the player's cafe, at a time in Unix seconds.
	Only customers served while an event with a goal is on count.
]]
function Module:RecordServed(player: Player, now: number)
	const event = EventRules.activeEvent(now)
	if not event or #EventGoalCatalog.getMilestones(event.Id) == 0 then
		return
	end
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.EventGoals = table.clone(current.EventGoals)
		const goal = current.EventGoals[event.Id] or { Served = 0, Claimed = {} }
		nextData.EventGoals[event.Id] = { Served = goal.Served + 1, Claimed = goal.Claimed }
		return nextData
	end)
end

--[[
	Gives the reward of a reached milestone of the event that can be claimed at
	a time in Unix seconds, once. Returns the event's id when it was given, else
	nil, changing nothing: for a milestone that isn't real, isn't reached or was
	already claimed, for an egg reward when the bag is full, or when no event
	can be claimed now.
]]
function Module:ClaimAt(player: Player, milestone: unknown, now: number): string?
	-- A number that isn't a whole one, NaN included, fails the remainder test.
	if typeof(milestone) ~= "number" or milestone % 1 ~= 0 then
		return nil
	end
	const event = EventRules.claimableEvent(now)
	const data = DataSharedService:GetData(player.UserId)
	if not event or not data then
		return nil
	end
	const target = EventGoalCatalog.getMilestones(event.Id)[milestone]
	const goal = data.EventGoals[event.Id] or { Served = 0, Claimed = {} }
	const key = tostring(milestone)
	if not target or goal.Served < target.Customers or goal.Claimed[key] then
		return nil
	end
	const reward = target.Reward
	if reward.Kind == "Egg" and eggCount(data.Eggs) >= EggCatalog.MAX_EGGS then
		return nil
	end

	local egg: EggTypes.Egg? = nil
	if reward.Kind == "Egg" then
		egg = { Id = DataSharedService:TakeNextId(player.UserId) :: string, Tier = reward.Tier }
	end
	const claimed = DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.EventGoals = table.clone(current.EventGoals)
		const currentGoal = current.EventGoals[event.Id] or { Served = 0, Claimed = {} }
		const claimedNow = table.clone(currentGoal.Claimed)
		claimedNow[key] = true
		nextData.EventGoals[event.Id] = { Served = currentGoal.Served, Claimed = claimedNow }
		if egg then
			nextData.Eggs = table.clone(current.Eggs)
			nextData.Eggs[egg.Id] = egg
		elseif reward.Kind == "Cosmetic" then
			nextData.OwnedCosmetics = table.clone(current.OwnedCosmetics)
			nextData.OwnedCosmetics[reward.ItemId] = true
		end
		return nextData
	end)
	if not claimed then
		return nil
	end
	if reward.Kind == "Coins" then
		CurrencyServerService:AddCoins(player, reward.Amount, { Reason = "EventGoal" })
	end
	return event.Id
end

function Module:Init()
	EventNetwork.Claim.OnServerInvoke = function(player, milestone: unknown)
		const eventId = Module:ClaimAt(player, milestone, os.time())
		if eventId then
			AnalyticsService:LogCustomEvent(player, `EventClaim_{eventId}`, milestone :: number)
		end
		return eventId ~= nil
	end
end

return Module
