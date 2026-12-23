--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KittenMerge = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/KittenSystem/SystemPackage/KittenMerge"
)

local function kitten(id: string, extra: { [string]: any }?): any
	const made: { [string]: any } = { Id = id, BreedId = "Siamese", Job = "Resting" }
	if extra then
		for key, value in extra do
			made[key] = value
		end
	end
	return made
end

describe("KittenMerge", function()
	it("gives up the kittens with the least worn or styled first", function()
		const kittens = {
			keep = kitten("keep"),
			dressed = kitten("dressed", { Cosmetics = { Head = "Beanie" } }),
			styled = kitten("styled", { Fur = "Medium|ff5a5a,4dabf7" }),
			plain = kitten("plain"),
			plainer = kitten("a-plain"),
		}

		const donors = KittenMerge.pickDonors(kittens, "keep")

		expect(donors).toEqual({ "a-plain", "plain" })
	end)

	it("needs two other resting kittens of the same breed that aren't Fluffier", function()
		const kittens = {
			keep = kitten("keep"),
			working = kitten("working", { Job = "Working" }),
			following = kitten("following", { Job = "Following" }),
			fluffy = kitten("fluffy", { IsFluffier = true }),
			other = kitten("other", { BreedId = "Persian" }),
			one = kitten("one"),
		}

		expect(KittenMerge.pickDonors(kittens, "keep")).toBeNil()
	end)

	it("refuses a kitten that can't be merged itself", function()
		const kittens = {
			a = kitten("a", { IsFluffier = true }),
			b = kitten("b"),
			c = kitten("c"),
			d = kitten("d", { Job = "Working" }),
			e = kitten("e"),
		}

		expect(KittenMerge.pickDonors(kittens, "a")).toBeNil()
		expect(KittenMerge.pickDonors(kittens, "d")).toBeNil()
		expect(KittenMerge.pickDonors(kittens, "missing")).toBeNil()
	end)
end)
