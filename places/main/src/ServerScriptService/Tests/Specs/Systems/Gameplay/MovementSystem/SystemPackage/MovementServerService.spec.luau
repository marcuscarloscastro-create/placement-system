--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const MovementRules = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MovementSystem/SystemPackage/MovementRules"
)
const MovementServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/MovementSystem/SystemPackage/MovementServerService"
)

-- A fake player whose character is an unparented model with a humanoid.
local function newPlayer(): (any, Humanoid)
	const character = Instance.new("Model")
	const humanoid = Instance.new("Humanoid")
	humanoid.WalkSpeed = MovementRules.WALK_SPEED
	humanoid.Parent = character
	return { Character = character }, humanoid
end

const NOT_BOOLEANS: { { any } } = { { "yes" }, { 1 }, { {} }, { 0 } }

describe("MovementServerService", function()
	it("speeds the player up while they sprint and slows them when they stop", function()
		const player, humanoid = newPlayer()

		MovementServerService:SetSprinting(player, true)
		const sprinting = humanoid.WalkSpeed
		MovementServerService:SetSprinting(player, false)

		expect(sprinting).toBe(MovementRules.SPRINT_SPEED)
		expect(humanoid.WalkSpeed).toBe(MovementRules.WALK_SPEED)
		expect(MovementRules.SPRINT_SPEED).toBeGreaterThan(MovementRules.WALK_SPEED)
	end)

	it.each(NOT_BOOLEANS)(
		"refuses %s, which isn't a boolean, and leaves the speed alone",
		function(value: any)
			const player, humanoid = newPlayer()

			const accepted = MovementServerService:SetSprinting(player, value)

			expect(accepted).toBe(false)
			expect(humanoid.WalkSpeed).toBe(MovementRules.WALK_SPEED)
		end
	)
end)
