--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const KittenServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenServerService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const TradeRules =
	require("@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeRules")
const TradeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeServerService"
)

local nextUserId = 97000
local clock = 1000
local isNear = true
const known: { [number]: any } = {}
-- The last view and notice each fake player was sent.
local views: { [any]: any } = {}
local notices: { [any]: string } = {}
local requestsSeen: { [any]: any } = {}
-- How many kittens each fake player held at the moment they were saved.
local savedKittenCounts: { [any]: number } = {}

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

-- A loaded player holding the given kittens and eggs.
local function newPlayer(name: string, kittens: { any }?, eggs: { any }?): any
	nextUserId += 1
	const data = PlayerData.new()
	const ownedKittens: { any } = kittens or {}
	for _, kitten in ownedKittens do
		data.Kittens[kitten.Id] = kitten
	end
	const ownedEggs: { any } = eggs or {}
	for _, egg in ownedEggs do
		data.Eggs[egg.Id] = egg
	end
	DataSharedService:SetData(nextUserId, data)
	const player = { UserId = nextUserId, DisplayName = name }
	known[nextUserId] = player
	return player
end

local function kitten(id: string, extra: { [string]: any }?): any
	const made: { [string]: any } = { Id = id, BreedId = "Siamese", Job = "Resting" }
	const fields: { [string]: any } = extra or {}
	for key, value in fields do
		made[key] = value
	end
	return made
end

-- Two players who are trading, nothing offered yet.
local function startTrade(first: any, second: any)
	TradeServerService:RequestTrade(first, second.UserId)
	TradeServerService:RespondToRequest(second, first.UserId, true)
end

local function kittenBreeds(player: any): { string }
	const breeds = {}
	for _, owned in dataOf(player).Kittens do
		table.insert(breeds, (owned :: any).BreedId)
	end
	return breeds
end

local function count(items: { [string]: any }): number
	local total = 0
	for _ in items do
		total += 1
	end
	return total
end

beforeEach(function()
	clock += 100
	isNear = true
	views = {}
	notices = {}
	requestsSeen = {}
	savedKittenCounts = {}
	TradeServerService:SetEnvironment({
		findPlayer = function(userId)
			return known[userId]
		end,
		isNear = function()
			return isNear
		end,
		now = function()
			return clock
		end,
		sendView = function(player, view)
			views[player] = view or false
		end,
		sendNotice = function(player, text)
			notices[player] = text
		end,
		sendRequest = function(player, from)
			requestsSeen[player] = from
		end,
		clearRequest = function(player)
			requestsSeen[player] = nil
		end,
		saveNow = function(player)
			savedKittenCounts[player] = count(dataOf(player).Kittens)
		end,
	})
end)

describe("TradeServerService", function()
	it("swaps the offered items once both accept and the countdown ends", function()
		const first = newPlayer("Ann", { kitten("k1", { BreedId = "Siamese" }) }, {})
		const second = newPlayer("Ben", {}, { { Id = "e1", Tier = "Rare" } })
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetOffer(second, {}, { "e1" })

		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)
		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS - 1)
		const movedEarly = count(dataOf(first).Kittens) == 0

		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS)

		expect(movedEarly).toBe(false)
		expect(count(dataOf(first).Kittens)).toBe(0)
		expect(count(dataOf(first).Eggs)).toBe(1)
		expect(count(dataOf(second).Eggs)).toBe(0)
		expect(kittenBreeds(second)).toEqual({ "Siamese" })
		expect(views[first]).toBe(false)
		expect(notices[first]).toBe("Trade complete!")
	end)

	it("saves both players right after the items change hands, and not before", function()
		const first = newPlayer("Ann", { kitten("k1") })
		const second = newPlayer("Ben")
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)

		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS - 1)
		const savedEarly = next(savedKittenCounts) ~= nil
		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS)

		expect(savedEarly).toBe(false)
		expect(savedKittenCounts[first]).toBe(0)
		expect(savedKittenCounts[second]).toBe(1)
	end)

	it("hands over a kitten at rest with its fur style but not its cosmetics", function()
		const first = newPlayer("Ann", {
			kitten("k1", {
				Fur = "Medium|ff5a5a,4dabf7",
				IsFluffier = true,
				Cosmetics = { Head = "Beanie" },
			}),
		})
		const second = newPlayer("Ben")
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)

		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS)

		const received: any = next(dataOf(second).Kittens)
		const got: any = dataOf(second).Kittens[received]
		expect(got.Fur).toBe("Medium|ff5a5a,4dabf7")
		expect(got.IsFluffier).toBe(true)
		expect(got.Job).toBe("Resting")
		expect(got.Cosmetics).toBeNil()
	end)

	it("takes back both acceptances when an offer changes", function()
		const first = newPlayer("Ann", { kitten("k1"), kitten("k2") })
		const second = newPlayer("Ben", { kitten("k3") })
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)

		TradeServerService:SetOffer(first, { "k1", "k2" }, {})

		expect(views[first].MineAccepted).toBe(false)
		expect(views[first].TheirsAccepted).toBe(false)
		expect(views[first].CountdownEndsAt).toBeNil()
		TradeServerService:StepAt(clock + 1000)
		expect(count(dataOf(first).Kittens)).toBe(2)
	end)

	it("shows each player what the other offers", function()
		const first = newPlayer("Ann", { kitten("k1", { IsFluffier = true }) })
		const second = newPlayer("Ben")
		startTrade(first, second)

		TradeServerService:SetOffer(first, { "k1" }, {})

		expect(views[second].PartnerName).toBe("Ann")
		expect(#views[second].Theirs).toBe(1)
		expect(views[second].Theirs[1].BreedId).toBe("Siamese")
		expect(views[second].Theirs[1].IsFluffier).toBe(true)
	end)

	it("refuses offers of items the player can't give", function()
		const first = newPlayer("Ann", { kitten("busy", { Job = "Working" }) })
		const second = newPlayer("Ben", { kitten("theirs") })
		startTrade(first, second)

		const busy = TradeServerService:SetOffer(first, { "busy" }, {})
		const notOwned = TradeServerService:SetOffer(first, { "theirs" }, {})
		const malformed = TradeServerService:SetOffer(first, "busy", {})

		expect(busy).toBe(false)
		expect(notOwned).toBe(false)
		expect(malformed).toBe(false)
		expect(#views[first].Mine).toBe(0)
	end)

	it("calls the trade off when an offered kitten gets busy during the countdown", function()
		const first = newPlayer("Ann", { kitten("k1") })
		const second = newPlayer("Ben", { kitten("k2") })
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetOffer(second, { "k2" }, {})
		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)
		DataSharedService:UpdateData(first.UserId, function(current)
			const nextData = table.clone(current)
			nextData.Kittens = table.clone(current.Kittens)
			nextData.Kittens.k1 = kitten("k1", { Job = "Following" })
			return nextData
		end)

		TradeServerService:StepAt(clock + TradeRules.COUNTDOWN_SECONDS)

		expect(dataOf(first).Kittens.k1).never.toBeNil()
		expect(dataOf(second).Kittens.k2).never.toBeNil()
		expect(count(dataOf(first).Kittens)).toBe(1)
		expect(views[second]).toBe(false)
		expect(notices[second]).never.toBe("Trade complete!")
	end)

	it("won't lock in a trade the other side has no room for", function()
		const first = newPlayer("Ann", { kitten("k1") })
		const second = newPlayer("Ben")
		DataSharedService:UpdateData(second.UserId, function(current)
			const nextData = table.clone(current)
			nextData.Kittens = table.clone(current.Kittens)
			for index = 1, KittenServerService.MAX_KITTENS do
				nextData.Kittens[`f{index}`] = kitten(`f{index}`)
			end
			return nextData
		end)
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})

		const accepted = TradeServerService:SetAccepted(first, true)

		expect(accepted).toBe(false)
		expect(views[first].MineAccepted).toBe(false)
	end)

	it("won't lock in when nothing is being traded", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		startTrade(first, second)

		expect(TradeServerService:SetAccepted(first, true)).toBe(false)
	end)

	it("lets a player take their yes back during the countdown", function()
		const first = newPlayer("Ann", { kitten("k1") })
		const second = newPlayer("Ben")
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})
		TradeServerService:SetAccepted(first, true)
		TradeServerService:SetAccepted(second, true)

		TradeServerService:SetAccepted(second, false)
		TradeServerService:StepAt(clock + 1000)

		expect(count(dataOf(first).Kittens)).toBe(1)
		expect(views[first].CountdownEndsAt).toBeNil()
	end)

	it("ends the trade for both when a player leaves", function()
		const first = newPlayer("Ann", { kitten("k1") })
		const second = newPlayer("Ben")
		startTrade(first, second)
		TradeServerService:SetOffer(first, { "k1" }, {})

		TradeServerService:OnPlayerLeft(first)

		expect(views[second]).toBe(false)
		expect(notices[second]).toBe("Ann cancelled the trade.")
		expect(count(dataOf(first).Kittens)).toBe(1)
	end)

	it("asks only a player who is close, not busy and not the asker", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		const third = newPlayer("Cy")
		isNear = false
		const farAway = TradeServerService:RequestTrade(first, second.UserId)
		isNear = true
		const toSelf = TradeServerService:RequestTrade(first, first.UserId)
		const unknown = TradeServerService:RequestTrade(first, 1)
		const malformed = TradeServerService:RequestTrade(first, "Ben")
		startTrade(second, third)
		clock += 10
		const toBusy = TradeServerService:RequestTrade(first, second.UserId)

		expect(farAway).toBe(false)
		expect(toSelf).toBe(false)
		expect(unknown).toBe(false)
		expect(malformed).toBe(false)
		expect(toBusy).toBe(false)
		expect(requestsSeen[second]).toBeNil()
	end)

	it("opens a trade only when the asked player says yes to that asker", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		const third = newPlayer("Cy")
		TradeServerService:RequestTrade(first, second.UserId)

		const wrongAsker = TradeServerService:RespondToRequest(second, third.UserId, true)
		const noOne = TradeServerService:RespondToRequest(third, first.UserId, true)
		const declined = TradeServerService:RespondToRequest(second, first.UserId, false)

		expect(wrongAsker).toBe(false)
		expect(noOne).toBe(false)
		expect(declined).toBe(true)
		expect(views[first]).toBeNil()
		expect(notices[first]).toBe("Ben said no to trading.")
	end)

	it("drops a request nobody answers", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		TradeServerService:RequestTrade(first, second.UserId)

		TradeServerService:StepAt(clock + TradeRules.REQUEST_SECONDS)

		expect(requestsSeen[second]).toBeNil()
		expect(TradeServerService:RespondToRequest(second, first.UserId, true)).toBe(false)
		expect(notices[first]).toBe("Ben didn't answer.")
	end)

	it("tells the asked player when a request ran out, or their yes came too late", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		TradeServerService:RequestTrade(first, second.UserId)

		TradeServerService:StepAt(clock + TradeRules.REQUEST_SECONDS)
		const expiryNotice = notices[second]
		notices[second] = nil
		TradeServerService:RespondToRequest(second, first.UserId, true)

		expect(expiryNotice).toBe("Ann's trade request ran out.")
		expect(notices[second]).toBe("That trade request ran out.")
	end)

	it("holds back a player who sends requests too fast", function()
		const first = newPlayer("Ann")
		const second = newPlayer("Ben")
		TradeServerService:RequestTrade(first, second.UserId)
		TradeServerService:Cancel(first)

		const again = TradeServerService:RequestTrade(first, second.UserId)

		expect(again).toBe(false)
	end)
end)
