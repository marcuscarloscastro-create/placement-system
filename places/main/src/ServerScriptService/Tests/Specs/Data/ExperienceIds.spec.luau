--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const ExperienceIds = require("@game/ServerScriptService/Modules/Data/ExperienceIds")

describe("ExperienceIds", function()
	it("picks the id made in the experience that is running", function()
		const ciUniverse = ExperienceIds.UniverseIds.ci :: number

		const picked = ExperienceIds.pickFor(ciUniverse, { ci = 111, production = 999 })

		expect(picked).toBe(111)
	end)

	it("gives 0 when the running experience has no id for the product", function()
		const ciUniverse = ExperienceIds.UniverseIds.ci :: number

		const picked = ExperienceIds.pickFor(ciUniverse, { production = 999 })

		expect(picked).toBe(0)
	end)

	it("gives 0 in a place that isn't one of our experiences", function()
		const picked = ExperienceIds.pickFor(0, { ci = 111, staging = 222, production = 999 })

		expect(picked).toBe(0)
	end)
end)
