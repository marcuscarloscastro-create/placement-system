--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CosmeticCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/CosmeticCatalog"
)
const KittenAccessories = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/KittenAccessories"
)
const KittenCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenCatalog"
)
const KittenFits = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CosmeticsSystem/SystemPackage/KittenFits"
)

-- A stand-in kitten: a measured breed's name with a head and a body.
local function newKitten(): Model
	const model = Instance.new("Model")
	model.Name = "AmericanShorthair"
	for _, name in { "Head", "Body" } do
		const part = Instance.new("Part")
		part.Name = name
		part.Size = Vector3.new(1.5, 1.2, 1.4)
		part.Parent = model
	end
	-- Real kitten models have a primary part, which keeps their pivot still.
	model.PrimaryPart = model:FindFirstChild("Body") :: BasePart
	return model
end

describe("KittenAccessories", function()
	it("draws every kitten cosmetic when it is worn", function()
		local problems = {}
		for _, item in CosmeticCatalog.getItemsOfKind("Kitten") do
			const model = newKitten()
			KittenAccessories.attach(model, { [item.Slot] = item.Id })
			const folder = model:FindFirstChild("Cosmetics")
			if not folder or #folder:GetChildren() == 0 then
				table.insert(problems, `{item.Id} draws nothing`)
			end
			model:Destroy()
		end

		expect(problems).toEqual({})
	end)

	it("takes every cosmetic off when the look is cleared", function()
		const model = newKitten()
		KittenAccessories.attach(model, { Hat = "PartyHat", Neck = "RedBow" })

		KittenAccessories.attach(model, {})

		expect(model:FindFirstChild("Cosmetics")).toBeNil()
		model:Destroy()
	end)

	it("knows the shape of every breed", function()
		local missing = {}
		for _, breed in KittenCatalog.Breeds do
			if not KittenFits.get(breed.Id) then
				table.insert(missing, breed.Id)
			end
		end

		expect(missing).toEqual({})
	end)

	it("puts every breed's eyes on its head, between the chin and the crown", function()
		local offenders = {}
		for _, breed in KittenCatalog.Breeds do
			const fit = KittenFits.get(breed.Id)
			if not fit then
				continue
			end
			const eyeY, eyeX = fit.Face[1], fit.Face[2]
			const halfWidth = (fit.Head[1] - fit.Head[2]) / 2
			const onHead = #fit.Face == 7
				and eyeY > fit.ChinY
				and eyeY < fit.Crown.Y
				and eyeX > 0.1
				and eyeX < halfWidth
			if not onHead then
				table.insert(offenders, breed.Id)
			end
		end

		expect(offenders).toEqual({})
	end)

	it("flaps worn wings after a wait and then settles them back", function()
		const model = newKitten()
		KittenAccessories.attach(model, { Back = "AngelWings" })
		const folder = model:FindFirstChild("Cosmetics") :: Folder
		const feather = folder:GetChildren()[1] :: BasePart
		const resting = feather.Position
		const start = os.clock() + 1000

		KittenAccessories.step(start)
		KittenAccessories.step(start + 0.45)
		const flapping = feather.Position
		KittenAccessories.step(start + 30)
		const settled = feather.Position

		expect((flapping - resting).Magnitude > 0.05).toBe(true)
		expect((settled - resting).Magnitude < 0.001).toBe(true)
		model:Destroy()
	end)
end)
