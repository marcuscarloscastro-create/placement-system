--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const beforeEach = JestGlobals.beforeEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")
const MonetizationCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationCatalog"
)
const MonetizationServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationServerService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const RARE_HATCH_PRODUCT = 1001
const EXTRA_HOUSE_PRODUCT = 1002

local nextUserId = 80000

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

local function placeRareEgg(data: PlayerData.PlayerData)
	data.Houses["1"] = EggRules.placeEgg({ Id = "egg", Tier = "Rare" }, os.time())
end

local function countEggs(data: PlayerData.PlayerData): number
	local count = 0
	for _ in data.Eggs do
		count += 1
	end
	return count
end

describe("MonetizationServerService", function()
	beforeEach(function()
		MonetizationCatalog.InstantHatch.Rare.ProductId = RARE_HATCH_PRODUCT
		MonetizationCatalog.ExtraHouse.ProductId = EXTRA_HOUSE_PRODUCT
	end)

	it("an instant hatch purchase makes the waiting egg ready", function()
		local player = newPlayer(placeRareEgg)
		MonetizationServerService:BeginInstantHatch(player, 1)

		local granted = MonetizationServerService:GrantProduct(player, RARE_HATCH_PRODUCT, "p1")

		expect(granted).toBe(true)
		local placed = dataOf(player).Houses["1"]
		expect(EggRules.isReady(placed :: any, os.time())).toBe(true)
	end)

	it("an instant hatch for an egg that is gone gives an egg of its tier instead", function()
		local player = newPlayer()

		local granted = MonetizationServerService:GrantProduct(player, RARE_HATCH_PRODUCT, "p1")

		expect(granted).toBe(true)
		expect(countEggs(dataOf(player))).toBe(1)
	end)

	it("an extra house purchase adds a house, or coins once every house is built", function()
		local player = newPlayer()
		local fullPlayer = newPlayer(function(data)
			data.HouseCount = MonetizationCatalog.MAX_HOUSES
		end)

		MonetizationServerService:GrantProduct(player, EXTRA_HOUSE_PRODUCT, "p1")
		MonetizationServerService:GrantProduct(fullPlayer, EXTRA_HOUSE_PRODUCT, "p2")

		expect(dataOf(player).HouseCount).toBe(2)
		expect(dataOf(fullPlayer).HouseCount).toBe(MonetizationCatalog.MAX_HOUSES)
		expect(dataOf(fullPlayer).Coins).toBe(
			PlayerData.STARTING_COINS + MonetizationCatalog.EXTRA_HOUSE_FALLBACK_COINS
		)
	end)

	it("a receipt sent twice grants only once", function()
		local player = newPlayer()

		MonetizationServerService:GrantProduct(player, EXTRA_HOUSE_PRODUCT, "p1")
		local second = MonetizationServerService:GrantProduct(player, EXTRA_HOUSE_PRODUCT, "p1")

		expect(second).toBe(true)
		expect(dataOf(player).HouseCount).toBe(2)
	end)

	it(
		"a receipt is left for later when the data isn't loaded or the product is unknown",
		function()
			local player = newPlayer()
			local stranger: any = { UserId = 1 }

			local unknown = MonetizationServerService:GrantProduct(player, 5555, "p1")
			local unloaded =
				MonetizationServerService:GrantProduct(stranger, EXTRA_HOUSE_PRODUCT, "p2")

			expect(unknown).toBe(false)
			expect(unloaded).toBe(false)
			expect(dataOf(player).HouseCount).toBe(1)
		end
	)

	it("offers a product only while it is created and still useful", function()
		local waiting = newPlayer(placeRareEgg)
		local empty = newPlayer()
		MonetizationCatalog.InstantHatch.Rare.ProductId = 0

		local notCreated = MonetizationServerService:GetInstantHatchProduct(waiting, 1)
		MonetizationCatalog.InstantHatch.Rare.ProductId = RARE_HATCH_PRODUCT
		local created = MonetizationServerService:GetInstantHatchProduct(waiting, 1)
		local noEgg = MonetizationServerService:GetInstantHatchProduct(empty, 1)

		expect(notCreated).toBeNil()
		expect(created).toBe(RARE_HATCH_PRODUCT)
		expect(noEgg).toBeNil()
	end)
end)
