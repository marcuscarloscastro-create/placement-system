--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const TutorialRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialRules"
)
const TutorialServerService = require(
	"@game/ServerScriptService/Modules/Systems/Progression/TutorialSystem/SystemPackage/TutorialServerService"
)

local nextUserId = 50000
-- What each finish told the player's client: true when it came with a reward.
local finished: { boolean } = {}

local function newPlayer(edit: ((PlayerData.PlayerData) -> ())?): any
	nextUserId += 1
	const data = PlayerData.new()
	if edit then
		edit(data)
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

local function countEggs(data: PlayerData.PlayerData): number
	local count = 0
	for _ in data.Eggs do
		count += 1
	end
	return count
end

local function addWorkingKitten(data: PlayerData.PlayerData)
	data.Kittens["k"] = { Id = "k", BreedId = "Siamese", Job = "Working" } :: any
end

describe("TutorialServerService", function()
	beforeEach(function()
		finished = {}
		TutorialServerService:SetEnvironment({
			sendFinished = function(_player, rewarded)
				table.insert(finished, rewarded)
			end,
		})
	end)

	describe("beginning", function()
		it("starts a new player at step 1 and a veteran at done", function()
			const fresh = newPlayer()
			const veteran = newPlayer(function(data)
				data.Kittens["k"] = { Id = "k", BreedId = "Siamese", Job = "Resting" } :: any
			end)

			TutorialServerService:Begin(fresh)
			TutorialServerService:Begin(veteran)

			expect(dataOf(fresh).TutorialStep).toBe(1)
			expect(dataOf(veteran).TutorialStep).toBe(TutorialRules.STEP_DONE)
		end)

		it("doesn't restart a tutorial that already has a saved step", function()
			const player = newPlayer(function(data)
				data.TutorialStep = 2
			end)

			TutorialServerService:Begin(player)

			expect(dataOf(player).TutorialStep).toBe(2)
		end)
	end)

	describe("refreshing", function()
		it("saves a later step once the player's data shows it", function()
			const player = newPlayer(function(data)
				data.TutorialStep = 1
				addWorkingKitten(data)
			end)

			TutorialServerService:Refresh(player)

			expect(dataOf(player).TutorialStep).toBe(3)
			expect(#finished).toBe(0)
		end)

		it("finishes with one Common egg, once, and tells the player", function()
			const player = newPlayer(function(data)
				data.TutorialStep = 3
				addWorkingKitten(data)
				data.FunnelStep = 4
			end)

			TutorialServerService:Refresh(player)
			TutorialServerService:Refresh(player)

			expect(dataOf(player).TutorialStep).toBe(TutorialRules.STEP_DONE)
			expect(countEggs(dataOf(player))).toBe(1)
			expect(finished).toEqual({ true })
			for _, egg in dataOf(player).Eggs do
				expect((egg :: any).Tier).toBe("Common")
			end
		end)

		it("finishes without an egg when the bag is full", function()
			const player = newPlayer(function(data)
				data.TutorialStep = 3
				addWorkingKitten(data)
				data.FunnelStep = 4
				for index = 1, EggCatalog.MAX_EGGS do
					data.Eggs[`full{index}`] = { Id = `full{index}`, Tier = "Common" } :: any
				end
			end)

			TutorialServerService:Refresh(player)

			expect(dataOf(player).TutorialStep).toBe(TutorialRules.STEP_DONE)
			expect(countEggs(dataOf(player))).toBe(EggCatalog.MAX_EGGS)
		end)
	end)

	describe("skipping", function()
		it("ends the tutorial with no reward", function()
			const player = newPlayer(function(data)
				data.TutorialStep = 2
			end)

			TutorialServerService:Skip(player)

			expect(dataOf(player).TutorialStep).toBe(TutorialRules.STEP_DONE)
			expect(countEggs(dataOf(player))).toBe(0)
			expect(finished).toEqual({ false })
		end)

		it("does nothing for a player who isn't in the tutorial", function()
			const player = newPlayer(function(data)
				data.TutorialStep = TutorialRules.STEP_DONE
			end)

			TutorialServerService:Skip(player)

			expect(#finished).toBe(0)
		end)
	end)
end)
