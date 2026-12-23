--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CompanionRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CompanionSystem/SystemPackage/CompanionRules"
)

describe("CompanionRules", function()
	it("stands behind and to the right of an owner who faces -Z", function()
		local target = CompanionRules.getTarget(Vector3.new(10, 0, 20), Vector3.new(0, 0, -1))

		expect(target.X).toBeCloseTo(10 + CompanionRules.FOLLOW_SIDE)
		expect(target.Z).toBeCloseTo(20 + CompanionRules.FOLLOW_BEHIND)
	end)

	it("moves toward its spot without passing it", function()
		local from = Vector3.new(0, 0, 0)
		local target = Vector3.new(0, 0, 5)

		local oneFrame, isMovingFirst = CompanionRules.step(from, target, 1 / 60)
		local longFrame, isMovingLong = CompanionRules.step(from, target, 10)

		expect(isMovingFirst).toBe(true)
		expect(oneFrame.Z > 0 and oneFrame.Z < 5).toBe(true)
		expect(isMovingLong).toBe(true)
		expect(longFrame.Z).toBeCloseTo(5)
	end)

	it("sits still once it is near its spot and follows the spot's height", function()
		local position, isMoving =
			CompanionRules.step(Vector3.new(0, 0, 0), Vector3.new(0.3, 4, 0), 1 / 60)

		expect(isMoving).toBe(false)
		expect(position.X).toBe(0)
		expect(position.Y).toBe(4)
	end)

	it("appears at its spot instead of running when left far behind", function()
		local target = Vector3.new(CompanionRules.TELEPORT_DISTANCE + 10, 0, 0)

		local position, isMoving = CompanionRules.step(Vector3.zero, target, 1 / 60)

		expect(position).toEqual(target)
		expect(isMoving).toBe(false)
	end)

	it("reads back the cosmetics it was encoded from and drops malformed parts", function()
		local encoded = CompanionRules.encodeLook({ Hat = "Beanie", Neck = "RedBow" })

		local worn = CompanionRules.decodeLook(encoded .. ",junk,Back=")

		expect(worn).toEqual({ Hat = "Beanie", Neck = "RedBow" })
		expect(CompanionRules.decodeLook(5)).toEqual({})
	end)
end)
