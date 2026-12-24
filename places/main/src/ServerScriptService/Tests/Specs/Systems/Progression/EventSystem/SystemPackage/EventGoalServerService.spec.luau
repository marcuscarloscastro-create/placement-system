--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EventCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventCatalog"
)
const EventGoalCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalCatalog"
)
const EventGoalServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalServerService"
)
const EventRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventRules"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const EVENT = EventCatalog.Events[1]
const DURING = EVENT.StartsAt + 100
const MILESTONES = EventGoalCatalog.getMilestones(EVENT.Id)
local nextUserId = 96000

-- A fresh loaded player who has served `served` customers in the event and
-- holds `eggCount` eggs.
local function newPlayer(served: number, eggCount: number?): any
	nextUserId += 1
	const data = PlayerData.new()
	data.EventGoals[EVENT.Id] = { Served = served, Claimed = {} }
	for index = 1, eggCount or 0 do
		data.Eggs[`e{index}`] = { Id = `e{index}`, Tier = "Common" }
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

local function servedOf(player: any): number
	const goal = dataOf(player).EventGoals[EVENT.Id]
	return if goal then goal.Served else 0
end

local function isClaimed(player: any, milestone: number): boolean
	const goal = dataOf(player).EventGoals[EVENT.Id]
	return goal ~= nil and goal.Claimed[tostring(milestone)] == true
end

local function eggCountOf(player: any): number
	local count = 0
	for _ in dataOf(player).Eggs do
		count += 1
	end
	return count
end

-- The number of the first milestone that gives a reward of this kind.
local function milestoneGiving(kind: string): number
	for index, milestone in MILESTONES do
		if milestone.Reward.Kind == kind then
			return index
		end
	end
	error(`no milestone gives {kind}`)
end

describe("EventGoalServerService", function()
	it("counts a served customer only while the event is on", function()
		const player = newPlayer(0)

		EventGoalServerService:RecordServed(player, EVENT.StartsAt - 1)
		EventGoalServerService:RecordServed(player, EVENT.EndsAt)
		expect(servedOf(player)).toBe(0)
		EventGoalServerService:RecordServed(player, DURING)

		expect(servedOf(player)).toBe(1)
	end)

	it.each({
		{ Kind = "Coins" },
		{ Kind = "Egg" },
		{ Kind = "Cosmetic" },
	})("gives a $Kind reward once", function(row)
		const milestone = milestoneGiving(row.Kind)
		const reward = MILESTONES[milestone].Reward
		const player = newPlayer(MILESTONES[milestone].Customers)
		const coinsBefore = dataOf(player).Coins

		const first = EventGoalServerService:ClaimAt(player, milestone, DURING)
		const coinsAfterFirst = dataOf(player).Coins
		const second = EventGoalServerService:ClaimAt(player, milestone, DURING)

		expect(first).toBe(EVENT.Id)
		expect(second).toBe(nil)
		if reward.Kind == "Coins" then
			expect(coinsAfterFirst).toBe(coinsBefore + reward.Amount)
		elseif reward.Kind == "Egg" then
			expect(eggCountOf(player)).toBe(1)
		else
			expect(dataOf(player).OwnedCosmetics[reward.ItemId]).toBe(true)
		end
		expect(dataOf(player).Coins).toBe(coinsAfterFirst)
	end)

	it("gives nothing for a milestone the player has not reached", function()
		const player = newPlayer(MILESTONES[1].Customers - 1)
		const coinsBefore = dataOf(player).Coins

		const claimed = EventGoalServerService:ClaimAt(player, 1, DURING)

		expect(claimed).toBe(nil)
		expect(dataOf(player).Coins).toBe(coinsBefore)
		expect(isClaimed(player, 1)).toBe(false)
	end)

	it("refuses a claim once the grace week after the event is over", function()
		const player = newPlayer(MILESTONES[1].Customers)
		const afterGrace = EVENT.EndsAt + EventRules.CLAIM_GRACE_SECONDS

		const claimed = EventGoalServerService:ClaimAt(player, 1, afterGrace)

		expect(claimed).toBe(nil)
		expect(isClaimed(player, 1)).toBe(false)
	end)

	it("keeps an egg reward waiting while the bag is full", function()
		const milestone = milestoneGiving("Egg")
		const player = newPlayer(MILESTONES[milestone].Customers, EggCatalog.MAX_EGGS)

		const whileFull = EventGoalServerService:ClaimAt(player, milestone, DURING)
		DataSharedService:UpdateData(player.UserId, function(current)
			const nextData = table.clone(current)
			nextData.Eggs = {}
			return nextData
		end)
		const afterRoom = EventGoalServerService:ClaimAt(player, milestone, DURING)

		expect(whileFull).toBe(nil)
		expect(afterRoom).toBe(EVENT.Id)
	end)

	it.each({
		{ Case = "a string", Milestone = "1" :: any },
		{ Case = "a fraction", Milestone = 1.5 },
		{ Case = "NaN", Milestone = 0 / 0 },
		{ Case = "a milestone that doesn't exist", Milestone = 99 },
	})("refuses $Case as the milestone", function(row)
		const player = newPlayer(MILESTONES[#MILESTONES].Customers)
		const coinsBefore = dataOf(player).Coins

		const claimed = EventGoalServerService:ClaimAt(player, row.Milestone, DURING)

		expect(claimed).toBe(nil)
		expect(dataOf(player).Coins).toBe(coinsBefore)
	end)
end)
