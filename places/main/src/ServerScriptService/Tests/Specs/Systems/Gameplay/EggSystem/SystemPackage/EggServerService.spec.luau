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
const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const EggServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggServerService"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 0

-- A fresh loaded player for each test, so no test sees another's data.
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

describe("EggServerService", function()
	local player: any

	beforeEach(function()
		player = newPlayer()
	end)

	it("buying an egg takes its price and adds the egg", function()
		const price = EggCatalog.getEgg("Common").Price

		const bought = EggServerService:BuyEgg(player, "Common")

		expect(bought).toBe(true)
		expect(dataOf(player).Coins).toBe(PlayerData.STARTING_COINS - price)
		expect(countEggs(dataOf(player))).toBe(1)
	end)

	describe("the Snowflake egg", function()
		local activeEvent: string? = nil

		beforeEach(function()
			activeEvent = nil
			EggServerService:SetEventProvider(function()
				return activeEvent
			end)
		end)

		it("can't be bought when Snow Day is off, and nothing changes", function()
			const buyer = newPlayer(function(data)
				data.Coins = 10000
			end)

			const bought = EggServerService:BuyEgg(buyer, "Snowflake")

			expect(bought).toBe(false)
			expect(dataOf(buyer).Coins).toBe(10000)
			expect(countEggs(dataOf(buyer))).toBe(0)
		end)

		it("is bought for its price while Snow Day is on", function()
			activeEvent = "SnowDay"
			const buyer = newPlayer(function(data)
				data.Coins = 10000
			end)

			const bought = EggServerService:BuyEgg(buyer, "Snowflake")

			expect(bought).toBe(true)
			expect(dataOf(buyer).Coins).toBe(10000 - EggCatalog.getEgg("Snowflake").Price)
			expect(countEggs(dataOf(buyer))).toBe(1)
		end)
	end)

	it.each({
		{ Case = "can't afford it", Coins = 10, Eggs = 0 },
		{ Case = "already holds 50 eggs", Coins = 1000, Eggs = 50 },
	})("a player who $Case gets nothing and keeps their coins", function(row)
		const buyer = newPlayer(function(data)
			data.Coins = row.Coins
			for index = 1, row.Eggs do
				data.Eggs[`e{index}`] = { Id = `e{index}`, Tier = "Common" }
			end
		end)

		const bought = EggServerService:BuyEgg(buyer, "Common")

		expect(bought).toBe(false)
		expect(dataOf(buyer).Coins).toBe(row.Coins)
		expect(countEggs(dataOf(buyer))).toBe(row.Eggs)
	end)

	it("puts an egg into an empty cat house", function()
		const owner = newPlayer(function(data)
			data.Eggs["7"] = { Id = "7", Tier = "Rare" }
		end)

		const placed = EggServerService:PlaceEgg(owner, "7", 1)

		expect(placed).toBe(true)
		expect(dataOf(owner).Eggs["7"]).toBeNil()
		expect((dataOf(owner).Houses["1"] :: any).Id).toBe("7")
	end)

	it("refuses an egg for a cat house that already holds one", function()
		const owner = newPlayer(function(data)
			data.Eggs["7"] = { Id = "7", Tier = "Rare" }
			data.Houses["1"] = EggRules.placeEgg({ Id = "3", Tier = "Common" }, os.time())
		end)

		const placed = EggServerService:PlaceEgg(owner, "7", 1)

		expect(placed).toBe(false)
		expect(dataOf(owner).Eggs["7"]).never.toBeNil()
		expect((dataOf(owner).Houses["1"] :: any).Id).toBe("3")
	end)

	it("hatches a ready egg into a kitten of a rarity the egg can roll", function()
		const owner = newPlayer(function(data)
			data.Houses["1"] = EggRules.placeEgg({ Id = "3", Tier = "Rare" }, 0)
		end)

		const kitten = EggServerService:HatchEgg(owner, 1)

		expect(kitten).never.toBeNil()
		const breed = KittenCatalog.getBreed((kitten :: any).BreedId)
		expect({ "Rare", "Epic" }).toContain((breed :: any).Rarity)
		expect(dataOf(owner).Kittens[(kitten :: any).Id]).never.toBeNil()
		expect(dataOf(owner).Houses["1"]).toBeNil()
	end)

	it("changes nothing when caring for a cat house with no need", function()
		const owner = newPlayer(function(data)
			data.Houses["1"] = EggRules.placeEgg({ Id = "3", Tier = "Rare" }, os.time())
		end)
		const before = dataOf(owner).Houses["1"]

		const cared = EggServerService:CareForEgg(owner, 1)

		expect(cared).toBe(false)
		expect(dataOf(owner).Houses["1"]).toBe(before)
	end)

	it(
		"starts a new player with one house holding a Rare starter egg that hatches in 10 seconds",
		function()
			EggServerService:GrantStarterEgg(player)

			const data = dataOf(player)
			const placed = data.Houses["1"] :: any
			expect(data.Coins).toBe(250)
			expect(data.HouseCount).toBe(1)
			expect(placed.Tier).toBe("Rare")
			expect(EggRules.getRemainingSeconds(placed, placed.PlacedAt)).toBe(10)
		end
	)

	it.each({
		{ Request = "BuyEgg", Arguments = { "Mythic" } :: { any } },
		{ Request = "PlaceEgg", Arguments = { "missing", 0 / 0 } :: { any } },
		{ Request = "CareForEgg", Arguments = { 99 } :: { any } },
		{ Request = "HatchEgg", Arguments = { "1" } :: { any } },
	})("refuses $Request with bad input", function(row)
		const owner = newPlayer()
		const before = dataOf(owner)

		const result = (EggServerService :: any)[row.Request](
			EggServerService,
			owner,
			table.unpack(row.Arguments)
		)

		expect(result == false or result == nil).toBe(true)
		expect(dataOf(owner)).toBe(before)
	end)
end)
