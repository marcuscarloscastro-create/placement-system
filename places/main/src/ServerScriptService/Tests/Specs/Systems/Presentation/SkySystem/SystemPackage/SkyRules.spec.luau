--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const SkyRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/SkySystem/SystemPackage/SkyRules"
)

describe("SkyRules", function()
	it("runs a whole day over DAY_SECONDS and stays inside 0 to 24", function()
		const start = SkyRules.getClockTime(0)
		const later = SkyRules.getClockTime(SkyRules.DAY_SECONDS / 2)
		const lowest = SkyRules.getClockTime(1_700_000_123.5)

		expect(start).toBe(SkyRules.START_HOUR)
		expect((later - start) % 24).toBeCloseTo(12, 5)
		expect(lowest).toBeGreaterThanOrEqual(0)
		expect(lowest).toBeLessThan(24)
	end)

	it.each({
		{ Hour = 2, Daylight = 0 },
		{ Hour = 5, Daylight = 0 },
		{ Hour = 6, Daylight = 0.5 },
		{ Hour = 12, Daylight = 1 },
		{ Hour = 18, Daylight = 0.5 },
		{ Hour = 22, Daylight = 0 },
	})("has daylight $Daylight at hour $Hour", function(row)
		expect(SkyRules.getDaylight(row.Hour)).toBeCloseTo(row.Daylight, 5)
	end)

	it("gives every client and the server the same weather at the same time", function()
		const time = 1_700_000_000

		expect(SkyRules.getWeather(time)).toBe(SkyRules.getWeather(time + 1))
		expect(SkyRules.getWeather(time).Name).toBe(SkyRules.getWeather(time).Name)
	end)

	it("changes weather over time, and every kind comes up", function()
		const seen: { [string]: boolean } = {}

		for slot = 1, 500 do
			seen[SkyRules.getWeather(slot * SkyRules.WEATHER_SECONDS, true).Name] = true
		end

		for _, weather in SkyRules.Weathers do
			expect(seen[weather.Name]).toBe(true)
		end
	end)

	it("brings 10 percent more customers in cozy weather only", function()
		const bonuses: { [string]: number } = {}

		for slot = 1, 500 do
			const time = slot * SkyRules.WEATHER_SECONDS
			bonuses[SkyRules.getWeather(time).Name] = SkyRules.getCustomerMultiplier(time)
		end

		expect(bonuses.Clear).toBe(1)
		expect(bonuses.Cloudy).toBe(1)
		expect(bonuses.Rain).toBeCloseTo(1.1, 5)
		expect(bonuses.Petals).toBeCloseTo(1.1, 5)
	end)

	it("leaves snow out of the weather unless snow is on", function()
		const snowSlots: { number } = {}

		for slot = 1, 500 do
			const time = slot * SkyRules.WEATHER_SECONDS
			if
				SkyRules.getWeather(time).Name == "Snow"
				or SkyRules.getWeather(time, false).Name == "Snow"
			then
				table.insert(snowSlots, slot)
			end
		end

		expect(snowSlots).toEqual({})
	end)

	it("brings snow in about a third of the weather slots when snow is on", function()
		local snowy = 0
		const slots = 3000

		for slot = 1, slots do
			if SkyRules.getWeather(slot * SkyRules.WEATHER_SECONDS, true).Name == "Snow" then
				snowy += 1
			end
		end

		expect(snowy / slots).toBeGreaterThan(0.28)
		expect(snowy / slots).toBeLessThan(0.38)
	end)

	it("counts snow as cozy weather for customers", function()
		local snowTime = nil
		for slot = 1, 500 do
			const time = slot * SkyRules.WEATHER_SECONDS
			if SkyRules.getWeather(time, true).Name == "Snow" then
				snowTime = time
				break
			end
		end

		expect(snowTime).never.toBe(nil)
		expect(SkyRules.getCustomerMultiplier(snowTime :: number, true)).toBeCloseTo(1.1, 5)
	end)
end)
