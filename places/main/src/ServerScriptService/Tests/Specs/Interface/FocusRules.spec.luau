--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const FocusRules = require("@game/ServerScriptService/Modules/Interface/FocusRules")

type Candidate = FocusRules.Candidate

local function button(x: number, y: number, isVisible: boolean?, isSelectable: boolean?): Candidate
	return {
		Position = Vector2.new(x, y),
		IsVisible = isVisible ~= false,
		IsSelectable = isSelectable ~= false,
	}
end

describe("FocusRules", function()
	it("starts on the left-most button of the top row", function()
		const candidates = { button(200, 100), button(50, 104), button(10, 300) }

		expect(FocusRules.pickDefault(candidates)).toBe(2)
	end)

	it("skips buttons a player can't see or select", function()
		const candidates = { button(10, 10, false), button(20, 10, true, false), button(80, 200) }

		expect(FocusRules.pickDefault(candidates)).toBe(3)
	end)

	it("picks nothing when no button can take focus", function()
		expect(FocusRules.pickDefault({ button(10, 10, false) })).toBe(nil)
	end)
end)
