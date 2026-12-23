--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DailyRewardServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const DAY = 86400
local nextUserId = 95000

-- A fresh loaded player who has already claimed `claims` rewards.
local function newPlayer(claims: number, eggCount: number?): any
	nextUserId += 1
	const data = PlayerData.new()
	data.DailyClaims = claims
	for index = 1, eggCount or 0 do
		data.Eggs[`e{index}`] = { Id = `e{index}`, Tier = "Common" }
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

local function eggCount(player: any): number
	local count = 0
	for _ in dataOf(player).Eggs do
		count += 1
	end
	return count
end

describe("DailyRewardServerService", function()
	it("pays coins for a coin day and refuses a second claim the same day", function()
		const player = newPlayer(0)
		const coinsBefore = dataOf(player).Coins

		const first = DailyRewardServerService:ClaimAt(player, 20000 * DAY + 10)
		const second = DailyRewardServerService:ClaimAt(player, 20000 * DAY + 5000)

		expect(first).toBe(true)
		expect(second).toBe(false)
		expect(dataOf(player).Coins).toBeGreaterThan(coinsBefore)
		expect(dataOf(player).DailyClaims).toBe(1)
	end)

	it("pays the next reward on the next day, even after days were missed", function()
		const player = newPlayer(0)
		DailyRewardServerService:ClaimAt(player, 20000 * DAY)

		const claimed = DailyRewardServerService:ClaimAt(player, 20009 * DAY)

		expect(claimed).toBe(true)
		expect(dataOf(player).DailyClaims).toBe(2)
	end)

	it("gives a Rare egg on day seven", function()
		const player = newPlayer(6)

		const claimed = DailyRewardServerService:ClaimAt(player, 20000 * DAY)

		expect(claimed).toBe(true)
		expect(eggCount(player)).toBe(1)
		for _, egg in dataOf(player).Eggs do
			expect((egg :: any).Tier).toBe("Rare")
		end
	end)

	it("keeps the reward waiting while the bag is too full for the egg", function()
		const player = newPlayer(6, EggCatalog.MAX_EGGS)

		const claimed = DailyRewardServerService:ClaimAt(player, 20000 * DAY)

		expect(claimed).toBe(false)
		expect(dataOf(player).DailyClaims).toBe(6)
		expect(eggCount(player)).toBe(EggCatalog.MAX_EGGS)
	end)
end)
