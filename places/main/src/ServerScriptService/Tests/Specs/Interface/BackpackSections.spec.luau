--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BackpackSections = require("@game/ServerScriptService/Modules/Interface/BackpackSections")

local function tile(id: string, rarity: any): any
	return { Id = id, Kind = if rarity then "Kitten" else "Egg", Name = id, Rarity = rarity }
end

describe("BackpackSections", function()
	it("lists the eggs, then each rarity from the rarest down, skipping empty ones", function()
		const sections = BackpackSections.build({
			tile("k1", "Common"),
			tile("e1", nil),
			tile("k2", "UltraLegendary"),
			tile("k3", "Common"),
			tile("k4", "Rare"),
		})

		const keys = {}
		for _, section in sections do
			table.insert(keys, section.Key)
		end
		expect(keys).toEqual({ "Eggs", "UltraLegendary", "Rare", "Common" })
	end)

	it("keeps the bag's order inside a section", function()
		const sections =
			BackpackSections.build({ tile("a", "Rare"), tile("b", "Rare"), tile("c", "Rare") })

		const ids = {}
		for _, item in sections[1].Items do
			table.insert(ids, item.Id)
		end
		expect(ids).toEqual({ "a", "b", "c" })
	end)

	it("has no sections for an empty bag", function()
		expect(BackpackSections.build({})).toEqual({})
	end)
end)
