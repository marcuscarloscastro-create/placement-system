--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DailyRewardRules = require(
	"@game/ServerScriptService/Modules/Systems/Economy/DailyRewardSystem/SystemPackage/DailyRewardRules"
)
const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")

const DAY = 86400

local function state(lastDay: number, claims: number, eggCount: number?): any
	const eggs = {}
	for index = 1, eggCount or 0 do
		eggs[tostring(index)] = true
	end
	return { LastDailyClaimDay = lastDay, DailyClaims = claims, Eggs = eggs }
end

describe("DailyRewardRules", function()
	it.each({
		{ Case = "a day they haven't claimed", Last = 19999, Claims = 3, Blocked = false },
		{ Case = "a first ever claim", Last = 0, Claims = 0, Blocked = false },
		{ Case = "a day they already claimed", Last = 20000, Claims = 3, Blocked = true },
	})("allows or blocks a claim: $Case", function(row)
		const status = DailyRewardRules.getStatus(state(row.Last, row.Claims), 20000 * DAY + 5)

		expect(status.Block ~= nil).toBe(row.Blocked)
	end)

	it("moves one step on per claim and starts over after the last", function()
		const now = 20000 * DAY

		expect(DailyRewardRules.getStatus(state(0, 0), now).Step).toBe(1)
		expect(DailyRewardRules.getStatus(state(0, 6), now).Step).toBe(7)
		expect(DailyRewardRules.getStatus(state(0, 7), now).Step).toBe(1)
		expect(DailyRewardRules.getStatus(state(0, 8), now).Step).toBe(2)
	end)

	it("makes day seven an egg, and an egg can't be claimed with a full bag", function()
		const now = 20000 * DAY
		const eggDay = DailyRewardRules.getStatus(state(0, 6), now)
		const fullBag = DailyRewardRules.getStatus(state(0, 6, EggCatalog.MAX_EGGS), now)
		const fullBagOnCoinDay = DailyRewardRules.getStatus(state(0, 0, EggCatalog.MAX_EGGS), now)

		expect(eggDay.Reward.Kind).toBe("Egg")
		expect(eggDay.Block).toBeNil()
		expect(fullBag.Block).toBe("BagFull")
		expect(fullBagOnCoinDay.Block).toBeNil()
	end)

	it("counts down to the next midnight UTC", function()
		const status = DailyRewardRules.getStatus(state(0, 0), 20000 * DAY + 3600)

		expect(status.SecondsUntilNextDay).toBe(DAY - 3600)
	end)
end)
