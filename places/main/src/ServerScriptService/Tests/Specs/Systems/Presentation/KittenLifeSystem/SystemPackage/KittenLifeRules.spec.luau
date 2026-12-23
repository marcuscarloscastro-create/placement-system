--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const KittenLifeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/KittenLifeSystem/SystemPackage/KittenLifeCatalog"
)
const KittenLifeRules = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/KittenLifeSystem/SystemPackage/KittenLifeRules"
)

const RANGE = KittenLifeCatalog.MEOW_RANGE

describe("KittenLifeRules", function()
	it("squashes the head in the middle of a blink and restores it at both ends", function()
		const start = KittenLifeRules.getBlinkScale(0)
		const middle = KittenLifeRules.getBlinkScale(0.5)
		const finish = KittenLifeRules.getBlinkScale(1)

		expect(start.Y).toBeCloseTo(1, 5)
		expect(finish.Y).toBeCloseTo(1, 5)
		expect(middle.Y).toBeLessThan(1)
		expect(middle.X).toBeGreaterThan(1)
	end)

	it("flattens the eyes in the middle of a blink and restores them at both ends", function()
		const start = KittenLifeRules.getEyeScale(0)
		const middle = KittenLifeRules.getEyeScale(0.5)
		const finish = KittenLifeRules.getEyeScale(1)

		expect(start.Y).toBeCloseTo(1, 5)
		expect(finish.Y).toBeCloseTo(1, 5)
		expect(middle.Y).toBeLessThan(0.3)
		expect(middle.X).toBe(1)
	end)

	it("waits a few seconds between blinks and longer between meows", function()
		expect(KittenLifeRules.getBlinkDelay(0)).toBeGreaterThan(2)
		expect(KittenLifeRules.getBlinkDelay(0.999)).toBeLessThan(8)
		expect(KittenLifeRules.getMeowDelay(0)).toBeGreaterThanOrEqual(
			KittenLifeRules.MEOW_COOLDOWN
		)
	end)

	it.each({
		{ Case = "a near kitten after the cooldown", Distance = 10, Since = 5, Meows = true },
		{ Case = "a kitten right at the edge of range", Distance = RANGE, Since = 5, Meows = true },
		{ Case = "a kitten past the range", Distance = RANGE + 1, Since = 5, Meows = false },
		{ Case = "a near kitten during the cooldown", Distance = 10, Since = 1, Meows = false },
		{
			Case = "a near kitten just as the cooldown ends",
			Distance = 10,
			Since = 4,
			Meows = true,
		},
	})("meows for $Case: $Meows", function(row)
		const now = 100

		const canMeow = KittenLifeRules.canMeow(now, now - row.Since, row.Distance, RANGE)

		expect(canMeow).toBe(row.Meows)
	end)
end)
