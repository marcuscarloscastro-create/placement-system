--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const LeaderboardRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/LeaderboardSystem/SystemPackage/LeaderboardRules"
)

describe("LeaderboardRules", function()
	it("numbers the entries and draws unfilled ranks empty", function()
		const lines = LeaderboardRules.getLines({
			{ Name = "Ann", Value = "9 Hearts" },
			{ Name = "Bo", Value = "4 Hearts" },
		}, 3)

		expect(#lines).toBe(3)
		expect(lines[1]).toEqual({ Label = "1. Ann", Value = "9 Hearts" })
		expect(lines[2].Label).toBe("2. Bo")
		expect(lines[3]).toEqual({ Label = "3. -", Value = "" })
	end)

	it("lists only the top ranks when there are more entries than slots", function()
		const lines = LeaderboardRules.getLines({
			{ Name = "Ann", Value = "3" },
			{ Name = "Bo", Value = "2" },
			{ Name = "Cleo", Value = "1" },
		}, 2)

		expect(#lines).toBe(2)
		expect(lines[2].Label).toBe("2. Bo")
	end)
end)
