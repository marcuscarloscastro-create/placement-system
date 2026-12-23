--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CafeRules =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeRules")

describe("CafeRules", function()
	it.each({
		{ Case = "no working kittens", Cuteness = {}, Income = 5 },
		{ Case = "one Common kitten", Cuteness = { 1 }, Income = 6 },
		{ Case = "a Rare, an Epic and a Legendary", Cuteness = { 4, 8, 16 }, Income = 33 },
	})("a cafe with $Case earns $Income coins a second", function(row)
		local income = CafeRules.getIncomePerSecond(row.Cuteness)

		expect(income).toBe(row.Income)
	end)

	it("multiplies a cafe's income by its decor multiplier", function()
		local income = CafeRules.getIncomePerSecond({ 1, 1 }, 1.5)

		expect(income).toBe(10.5)
	end)

	it.each({
		{ Case = "a Common kitten", Price = 20, Cuteness = 1, Tip = 1 },
		{ Case = "a Legendary kitten", Price = 20, Cuteness = 16, Tip = 16 },
	})("$Case serving a $Price coin order earns a $Tip coin tip", function(row)
		local tip = CafeRules.getTip(row.Price, row.Cuteness)

		expect(tip).toBe(row.Tip)
	end)
end)
