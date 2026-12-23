--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenModels = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenModels"
)
const KittenTypes = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenTypes"
)
const KittenVariants = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenVariants"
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
			if not KittenModels.get(breed.Id) then
				table.insert(missing, breed.Id)
			end
		end

		expect(missing).toEqual({})
	end)

	it("textures every mesh of a recolored breed", function()
		const untextured = {}

		for breedId, variant in KittenVariants.Variants do
			const model = KittenModels.get(breedId)
			if not model then
				table.insert(untextured, `{breedId} has no model`)
				continue
			end
			for _, descendant in model:GetDescendants() do
				if descendant:IsA("MeshPart") and not variant.Textures[descendant.Name] then
					table.insert(untextured, `{breedId} {descendant.Name}`)
				end
			end
		end

		expect(untextured).toEqual({})
	end)

	it("makes a Fluffier kitten half again as cute", function()
		const plain = KittenCatalog.getCuteness("Siamese")
		const fluffier = KittenCatalog.getCuteness("Siamese", true)

		expect(plain).toBeGreaterThan(0)
		expect(fluffier).toBe(plain * 1.5)
	end)
end)
