--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EggRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggRules")

type SaleRow = { Case: string, Tier: string, Event: string?, OnSale: boolean }

const SALE_ROWS: { SaleRow } = {
	{ Case = "a normal egg", Tier = "Rare", Event = nil, OnSale = true },
	{
		Case = "the Snowflake egg with no event on",
		Tier = "Snowflake",
		Event = nil,
		OnSale = false,
	},
	{
		Case = "the Snowflake egg during another event",
		Tier = "Snowflake",
		Event = "SpringBloom",
		OnSale = false,
	},
	{
		Case = "the Snowflake egg during Snow Day",
		Tier = "Snowflake",
		Event = "SnowDay",
		OnSale = true,
	},
}

describe("EggRules", function()
	it.each(SALE_ROWS)("is $OnSale for $Case", function(row: SaleRow)
		expect(EggRules.isForSale(row.Tier :: any, row.Event)).toBe(row.OnSale)
	end)

	it.each({
		{ Case = "Common egg", Tier = "Common", IsStarter = false, Seconds = 30 },
		{ Case = "Rare egg", Tier = "Rare", IsStarter = false, Seconds = 120 },
		{ Case = "Ultra Legendary egg", Tier = "UltraLegendary", IsStarter = false, Seconds = 600 },
		{ Case = "starter Rare egg", Tier = "Rare", IsStarter = true, Seconds = 10 },
	})("a $Case takes $Seconds seconds to hatch", function(row)
		local egg = { Id = "egg", Tier = row.Tier, IsStarter = row.IsStarter }

		local placed = EggRules.placeEgg(egg, 1000)

		expect(EggRules.getRemainingSeconds(placed, 1000)).toBe(row.Seconds)
	end)

	it("counts down with time and stops at zero", function()
		local placed = EggRules.placeEgg({ Id = "egg", Tier = "Rare" }, 1000)

		local halfway = EggRules.getRemainingSeconds(placed, 1060)
		local long = EggRules.getRemainingSeconds(placed, 5000)

		expect(halfway).toBe(60)
		expect(long).toBe(0)
	end)

	it.each({
		{ Cares = 1, Remaining = 108 },
		{ Cares = 5, Remaining = 60 },
		{ Cares = 6, Remaining = 60 },
	})("$Cares care tasks leave $Remaining of a 120 second egg", function(row)
		local placed = EggRules.placeEgg({ Id = "egg", Tier = "Rare" }, 1000)

		for _ = 1, row.Cares do
			placed = EggRules.applyCare(placed)
		end

		expect(EggRules.getRemainingSeconds(placed, 1000)).toBe(row.Remaining)
	end)

	it.each({
		{ Egg = "Rare", Roll = 0, Rarity = "Rare" },
		{ Egg = "Rare", Roll = 0.8499, Rarity = "Rare" },
		{ Egg = "Rare", Roll = 0.85, Rarity = "Epic" },
		{ Egg = "Rare", Roll = 0.9999, Rarity = "Epic" },
		{ Egg = "UltraLegendary", Roll = 0.9999, Rarity = "UltraLegendary" },
	})("a $Egg egg rolling $Roll hatches $Rarity", function(row)
		local rarity = EggRules.rollRarity(row.Egg, row.Roll)

		expect(rarity).toBe(row.Rarity)
	end)
end)
