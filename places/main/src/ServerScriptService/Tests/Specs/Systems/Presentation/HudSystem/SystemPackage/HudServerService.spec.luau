--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const HudServerService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/HudSystem/SystemPackage/HudServerService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 95000

-- A fresh loaded player with egg "e1" and kittens "k1" and "k2".
local function newPlayer(): any
	nextUserId += 1
	const data = PlayerData.new()
	data.Eggs.e1 = { Id = "e1", Tier = "Common" } :: any
	data.Kittens.k1 = { Id = "k1", BreedId = "Siamese", Job = "Resting", IsFluffier = false } :: any
	data.Kittens.k2 = { Id = "k2", BreedId = "Persian", Job = "Resting", IsFluffier = false } :: any
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function hotbarOf(player: any): { string }?
	return (DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData).Hotbar
end

describe("HudServerService", function()
	it("saves the pinned items in order, and an empty list too", function()
		const player = newPlayer()

		const saved = HudServerService:SetHotbar(player, { "k2", "e1" })
		const pins = hotbarOf(player)
		HudServerService:SetHotbar(player, {})

		expect(saved).toBe(true)
		expect(pins).toEqual({ "k2", "e1" })
		expect(hotbarOf(player)).toEqual({})
	end)

	it.each({
		{ Case = "an item the player doesn't have", Request = { "k1", "nope" } :: any },
		{ Case = "the same item twice", Request = { "k1", "k1" } :: any },
		{
			Case = "more than nine items",
			Request = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10" } :: any,
		},
		{ Case = "something that isn't a list", Request = "k1" :: any },
		{ Case = "a list with a gap", Request = { [1] = "k1", [3] = "k2" } :: any },
		{ Case = "an id that isn't text", Request = { 5 } :: any },
	})("refuses $Case", function(row)
		const player = newPlayer()

		const saved = HudServerService:SetHotbar(player, row.Request)

		expect(saved).toBe(false)
		expect(hotbarOf(player)).toBeNil()
	end)
end)
