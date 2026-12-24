--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const EventGoalRules = require(
	"@game/ServerScriptService/Modules/Systems/Progression/EventSystem/SystemPackage/EventGoalRules"
)

const THRESHOLDS = { 50, 150, 400 }

describe("EventGoalRules", function()
	it.each({
		{ Case = "nobody served", Served = 0, Reached = 0 },
		{ Case = "one short of the first", Served = 49, Reached = 0 },
		{ Case = "exactly the first", Served = 50, Reached = 1 },
		{ Case = "past the last", Served = 5000, Reached = 3 },
	})("reaches $Reached milestones with $Case", function(row)
		expect(EventGoalRules.reachedCount(THRESHOLDS, row.Served)).toBe(row.Reached)
	end)
end)
