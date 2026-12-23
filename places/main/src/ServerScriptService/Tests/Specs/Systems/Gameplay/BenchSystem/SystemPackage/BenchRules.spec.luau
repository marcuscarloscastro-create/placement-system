--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const BenchRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/BenchSystem/SystemPackage/BenchRules"
)

describe("BenchRules", function()
	it("puts two seats side by side along the bench, facing the way it faces", function()
		-- A bench turned a quarter turn, so its length runs along Z.
		const block = CFrame.new(10, 1, 20) * CFrame.Angles(0, math.rad(90), 0)

		const frames = BenchRules.getSeatFrames(block)

		expect((frames[1].Position - frames[2].Position).Magnitude).toBeCloseTo(
			BenchRules.SEAT_OFFSET * 2
		)
		expect(math.abs(frames[1].Position.Z - frames[2].Position.Z)).toBeCloseTo(
			BenchRules.SEAT_OFFSET * 2
		)
		expect(frames[1].LookVector.X).toBeCloseTo(block.LookVector.X)
		expect(frames[1].LookVector.Z).toBeCloseTo(block.LookVector.Z)
		expect(frames[1].Position.Y).toBeCloseTo(1 + BenchRules.SEAT_LIFT)
	end)

	it("seats a follower on the seat its owner isn't using", function()
		const frames = BenchRules.getSeatFrames(CFrame.new(0, 0, 0))

		expect(BenchRules.getMateSpot(frames, 1)).toEqual(frames[2].Position)
		expect(BenchRules.getMateSpot(frames, 2)).toEqual(frames[1].Position)
	end)
end)
