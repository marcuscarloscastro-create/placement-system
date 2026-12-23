--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)

describe("UpgradeCatalog", function()
	it.each({
		{ Upgrade = "Houses", Level = 1, Cost = 400 },
		{ Upgrade = "Houses", Level = 2, Cost = 960 },
	})("$Upgrade at level $Level costs $Cost to raise", function(row)
		local info = UpgradeCatalog.getUpgrade(row.Upgrade) :: UpgradeCatalog.UpgradeInfo

		local cost = UpgradeCatalog.getCost(info, row.Level)

		expect(cost).toBe(row.Cost)
	end)

	it("has no cost past an upgrade's top level", function()
		local info = UpgradeCatalog.getUpgrade("Decor") :: UpgradeCatalog.UpgradeInfo

		local cost = UpgradeCatalog.getCost(info, info.MaxLevel)

		expect(cost).toBeNil()
	end)

	it("makes every level of every upgrade cost more than the one before", function()
		local notRising = {}
		for _, id in UpgradeCatalog.Order do
			local info = UpgradeCatalog.getUpgrade(id) :: UpgradeCatalog.UpgradeInfo
			local previous = 0
			for level = info.StartLevel, info.MaxLevel - 1 do
				local cost = UpgradeCatalog.getCost(info, level) :: number
				if cost <= previous then
					table.insert(notRising, `{id} level {level}`)
				end
				previous = cost
			end
		end

		expect(notRising).toEqual({})
	end)

	it("adds ten percent per decor level and twenty per menu level", function()
		local decor = UpgradeCatalog.getDecorMultiplier(3)
		local menu = UpgradeCatalog.getMenuMultiplier(3)

		expect(decor).toBeCloseTo(1.2)
		expect(menu).toBeCloseTo(1.4)
	end)

	it.each({
		{ Case = "a fresh cafe earns the income boost alone", Decor = 1, Menu = 1, Income = 1.25 },
		{ Case = "raising Menu raises coins a second", Decor = 1, Menu = 3, Income = 1.75 },
		{ Case = "Decor and Menu both count", Decor = 3, Menu = 3, Income = 2.1 },
	})("$Case", function(row)
		local multiplier = UpgradeCatalog.getIncomeMultiplier(row.Decor, row.Menu)

		expect(multiplier).toBeCloseTo(row.Income)
	end)
end)
