--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)

describe("KittenCatalog", function()
	it("has at least one breed of every rarity", function()
		const empty = {}

		for _, rarity in KittenCatalog.Rarities do
			if #KittenCatalog.getBreedsOfRarity(rarity :: KittenTypes.Rarity) == 0 then
				table.insert(empty, rarity)
			end
		end

		expect(empty).toEqual({})
	end)

	it("has a model for every breed", function()
		const missing = {}

		for _, breed in KittenCatalog.Breeds do
			if not KittenTypes.Models:FindFirstChild(breed.Id) then
				table.insert(missing, breed.Id)
			end
		end

		expect(missing).toEqual({})
	end)
end)
