--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CafeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CafeSystem/SystemPackage/CafeServerService"
)
const EggServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggServerService"
)

describe("A player whose data hasn't loaded", function()
	it("has every client request refused", function()
		const stranger: any = { UserId = -1 }
		const requests: { [string]: () -> any } = {
			BuyEgg = function()
				return EggServerService:BuyEgg(stranger, "Common")
			end,
			PlaceEgg = function()
				return EggServerService:PlaceEgg(stranger, "1", 1)
			end,
			CareForEgg = function()
				return EggServerService:CareForEgg(stranger, 1)
			end,
			HatchEgg = function()
				return EggServerService:HatchEgg(stranger, 1)
			end,
			AssignKitten = function()
				return CafeServerService:AssignKitten(stranger, "1")
			end,
			UnassignKitten = function()
				return CafeServerService:UnassignKitten(stranger, "1")
			end,
		}
		const accepted = {}

		for name, request in requests do
			if request() then
				table.insert(accepted, name)
			end
		end

		expect(accepted).toEqual({})
	end)
end)
