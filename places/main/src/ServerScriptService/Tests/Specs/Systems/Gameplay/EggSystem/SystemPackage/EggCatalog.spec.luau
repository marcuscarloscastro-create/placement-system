--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")

describe("EggCatalog", function()
	it("gives every egg odds that add up to 1", function()
		const offenders = {}

		for tier, egg in EggCatalog.Eggs do
			local total = 0
			for _, entry in egg.Odds do
				total += entry.Chance
			end
			if math.abs(total - 1) > 1e-9 then
				table.insert(offenders, `{tier} adds up to {total}`)
			end
		end

		expect(offenders).toEqual({})
	end)

	it("has a model for every egg", function()
		const missing = {}

		for tier in EggCatalog.Eggs do
			if not EggTypes.Eggs:FindFirstChild(tier) then
				table.insert(missing, tier)
			end
		end

		expect(missing).toEqual({})
	end)
end)
