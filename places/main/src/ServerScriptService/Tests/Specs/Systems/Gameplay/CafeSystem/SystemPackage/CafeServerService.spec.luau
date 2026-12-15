--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 0

-- A loaded player owning the given kittens, by id to breed, all resting.
local function newPlayer(kittens: { [string]: string }, working: { string }?): any
	nextUserId += 1
	const data = PlayerData.new()
	for id, breedId in kittens do
		data.Kittens[id] = { Id = id, BreedId = breedId, Job = "Resting" }
	end
	for _, id in (working or {}) :: { string } do
		(data.Kittens[id] :: any).Job = "Working"
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("CafeServerService", function()
	it("puts an assigned kitten to work in a cafe spot", function()
		const player = newPlayer({ k1 = "Persian" })

		const assigned = CafeServerService:AssignKitten(player, "k1")

		expect(assigned).toBe(true)
		expect((dataOf(player).Kittens.k1 :: any).Job).toBe("Working")
	end)

	it("refuses a kitten when all 3 cafe spots are taken", function()
		const player = newPlayer(
			{ k1 = "Persian", k2 = "Persian", k3 = "Persian", k4 = "Persian" },
			{ "k1", "k2", "k3" }
		)

		const assigned = CafeServerService:AssignKitten(player, "k4")

		expect(assigned).toBe(false)
		expect((dataOf(player).Kittens.k4 :: any).Job).toBe("Resting")
	end)

	it("refuses to assign a kitten that is already working", function()
		const player = newPlayer({ k1 = "Persian" }, { "k1" })
		const before = dataOf(player)

		const assigned = CafeServerService:AssignKitten(player, "k1")

		expect(assigned).toBe(false)
		expect(dataOf(player)).toBe(before)
	end)

	it("pays the order price plus the tip when a Legendary kitten serves", function()
		const player = newPlayer({ k1 = "Pebble" }, { "k1" })
		const coinsBefore = dataOf(player).Coins

		CafeServerService:DeliverOrder(player, "k1", 20)

		expect(dataOf(player).Coins).toBe(coinsBefore + 20 + 16)
	end)

	it.each({
		{ Request = "AssignKitten", Arguments = { 42 } :: { any } },
		{ Request = "UnassignKitten", Arguments = { { "k1" } } :: { any } },
	})("refuses $Request with bad input", function(row)
		const player = newPlayer({ k1 = "Persian" })
		const before = dataOf(player)

		const result = (CafeServerService :: any)[row.Request](
			CafeServerService,
			player,
			table.unpack(row.Arguments)
		)

		expect(result).toBe(false)
		expect(dataOf(player)).toBe(before)
	end)
end)
