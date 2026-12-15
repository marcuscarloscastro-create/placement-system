--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const Format = require("@game/ServerScriptService/Modules/Interface/Format")

const NUMBER_CASES: { { any } } = {
	{ 0, "0" },
	{ 999, "999" },
	{ 1000, "1,000" },
	{ -1500, "-1,500" },
	{ 1_234_567, "1.23M" },
	{ 12_345_678, "12.3M" },
}

const DURATION_CASES: { { any } } = {
	{ 0, "0s" },
	{ 59, "59s" },
	{ 60, "1m" },
	{ 90, "1m 30s" },
	{ 3900, "1h 5m" },
}

describe("Format", function()
	it.each(NUMBER_CASES)("shows %d as %s", function(value: number, expected: string)
		expect(Format.number(value)).toBe(expected)
	end)

	it.each(DURATION_CASES)("shows %d seconds as %s", function(seconds: number, expected: string)
		expect(Format.duration(seconds)).toBe(expected)
	end)
end)
