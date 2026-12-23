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

const RATE_CASES: { { any } } = {
	{ 5, "5" },
	{ 6.26, "6.3" },
	{ 48.04, "48" },
}

const DURATION_CASES: { { any } } = {
	{ 0, "0s" },
	{ 59, "59s" },
	{ 60, "1m" },
	{ 90, "1m 30s" },
	{ 3900, "1h 5m" },
}

const CLOCK_CASES: { { any } } = {
	{ 0, "12:00 AM" },
	{ 9.5, "9:30 AM" },
	{ 12, "12:00 PM" },
	{ 20.75, "8:45 PM" },
	{ 23.999, "11:59 PM" },
}

describe("Format", function()
	it.each(NUMBER_CASES)("shows %d as %s", function(value: number, expected: string)
		expect(Format.number(value)).toBe(expected)
	end)

	it.each(RATE_CASES)("shows a rate of %f as %s", function(value: number, expected: string)
		expect(Format.rate(value)).toBe(expected)
	end)

	it.each(DURATION_CASES)("shows %d seconds as %s", function(seconds: number, expected: string)
		expect(Format.duration(seconds)).toBe(expected)
	end)

	it.each(CLOCK_CASES)("shows hour %f as %s", function(hours: number, expected: string)
		expect(Format.clockTime(hours)).toBe(expected)
	end)
end)
