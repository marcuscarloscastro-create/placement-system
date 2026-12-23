--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TradeRules =
	require("@game/ServerScriptService/Modules/Systems/Social/TradeSystem/SystemPackage/TradeRules")

local function holdings(): any
	return {
		Kittens = {
			rest = { Id = "rest", BreedId = "Siamese", Job = "Resting" },
			work = { Id = "work", BreedId = "Siamese", Job = "Working" },
			follow = { Id = "follow", BreedId = "Siamese", Job = "Following" },
		},
		Eggs = { egg = { Id = "egg", Tier = "Common" } },
	}
end

local function ids(count: number): { string }
	const list = {}
	for index = 1, count do
		table.insert(list, `id{index}`)
	end
	return list
end

const REFUSED_OFFERS: { { any } } = {
	{ "a string for the kittens", "a", {} },
	{ "a number inside the list", { 5 }, {} },
	{ "an empty id", { "" }, {} },
	{ "the same id twice", { "a", "a" }, {} },
	{ "a list with a gap", { [1] = "a", [3] = "b" }, {} },
	{ "a dictionary", { a = "a" }, {} },
	{ "too many in all", ids(5), ids(4) },
	{ "an id longer than any real one", { string.rep("a", 40) }, {} },
}

describe("TradeRules.toOffer", function()
	it("takes two short lists of different ids", function()
		const offer = TradeRules.toOffer({ "a", "b" }, { "c" })

		expect(offer).toEqual({ Kittens = { "a", "b" }, Eggs = { "c" } })
	end)

	it.each(REFUSED_OFFERS)("refuses %s", function(_name: any, kittens: any, eggs: any)
		expect(TradeRules.toOffer(kittens, eggs)).toBeNil()
	end)

	it("refuses a missing eggs list", function()
		expect(TradeRules.toOffer({}, nil)).toBeNil()
	end)
end)

const UNGIVABLE_OFFERS: { { any } } = {
	{ "a working kitten", { Kittens = { "work" }, Eggs = {} } },
	{ "a following kitten", { Kittens = { "follow" }, Eggs = {} } },
	{ "a kitten the player doesn't have", { Kittens = { "ghost" }, Eggs = {} } },
	{ "an egg the player doesn't have", { Kittens = {}, Eggs = { "ghost" } } },
}

describe("TradeRules.findProblem", function()
	it("accepts a resting kitten and a bagged egg", function()
		const problem =
			TradeRules.findProblem(holdings(), { Kittens = { "rest" }, Eggs = { "egg" } })

		expect(problem).toBeNil()
	end)

	it.each(UNGIVABLE_OFFERS)("finds a problem with %s", function(_name: any, offer: any)
		expect(TradeRules.findProblem(holdings(), offer)).never.toBeNil()
	end)
end)

describe("TradeRules.hasRoom", function()
	const limits = { MaxKittens = 3, MaxEggs = 1 }
	const none = { Kittens = {}, Eggs = {} }

	it("refuses a side that would end up over a limit", function()
		const full = holdings()

		const room = TradeRules.hasRoom(full, none, { Kittens = { "x" }, Eggs = {} }, limits)

		expect(room).toBe(false)
	end)

	it("counts what the side gives away", function()
		const full = holdings()
		const giving = { Kittens = { "rest" }, Eggs = {} }

		const room = TradeRules.hasRoom(full, giving, { Kittens = { "x" }, Eggs = {} }, limits)

		expect(room).toBe(true)
	end)
end)
