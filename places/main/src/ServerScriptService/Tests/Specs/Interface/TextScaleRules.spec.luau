--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const TextScaleRules = require("@game/ServerScriptService/Modules/Interface/TextScaleRules")

-- Measured height, authored size, expected scale.
const SCALE_CASES: { { any } } = {
	{ 140, 100, 1.4 },
	{ 300, 100, 2 },
	{ 80, 100, 1 },
	{ 0 / 0, 100, 1 },
}

describe("TextScaleRules", function()
	it.each(SCALE_CASES)(
		"scales text measured at %f for size %f by %f",
		function(measured: number, size: number, expected: number)
			expect(TextScaleRules.fromMeasure(measured, size)).toBeCloseTo(expected)
		end
	)
end)
