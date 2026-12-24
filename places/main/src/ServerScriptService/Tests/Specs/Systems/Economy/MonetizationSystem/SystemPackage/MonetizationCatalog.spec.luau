--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const MonetizationCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/MonetizationSystem/SystemPackage/MonetizationCatalog"
)

describe("MonetizationCatalog", function()
	it("has an instant-hatch product slot for every egg", function()
		const missing = {}

		for tier in EggCatalog.Eggs do
			if not MonetizationCatalog.InstantHatch[tier] then
				table.insert(missing, tier)
			end
		end

		expect(missing).toEqual({})
	end)
end)
