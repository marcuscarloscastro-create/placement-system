--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CompanionServerService = require(
	"@game/ServerScriptService/Modules/Systems/Gameplay/CompanionSystem/SystemPackage/CompanionServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 80000

-- A fresh loaded player for each test, with two resting kittens and one working.
local function newPlayer(): any
	nextUserId += 1
	const data = PlayerData.new()
	data.Kittens["a"] = { Id = "a", BreedId = "PeachShorthair", Job = "Resting" }
	data.Kittens["b"] = { Id = "b", BreedId = "Siamese", Job = "Resting" }
	data.Kittens["w"] = { Id = "w", BreedId = "Persian", Job = "Working" }
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function jobOf(player: any, kittenId: string): string
	const data = DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
	return (data.Kittens[kittenId] :: any).Job
end

describe("CompanionServerService", function()
	it("makes a resting kitten follow, and a second follower replaces the first", function()
		local player = newPlayer()

		local first = CompanionServerService:FollowKitten(player, "a")
		local second = CompanionServerService:FollowKitten(player, "b")

		expect(first).toBe(true)
		expect(second).toBe(true)
		expect(jobOf(player, "a")).toBe("Resting")
		expect(jobOf(player, "b")).toBe("Following")
	end)

	it.each({
		{ Case = "a working kitten", Kitten = "w" },
		{ Case = "a kitten they don't have", Kitten = "zz" },
		{ Case = "something that isn't an id", Kitten = 5 :: any },
	})("refuses to follow with $Case", function(row)
		local player = newPlayer()

		local followed = CompanionServerService:FollowKitten(player, row.Kitten)

		expect(followed).toBe(false)
		expect(jobOf(player, "w")).toBe("Working")
		expect(jobOf(player, "a")).toBe("Resting")
	end)

	it("sends a follower back to rest, and refuses a kitten that isn't following", function()
		local player = newPlayer()
		CompanionServerService:FollowKitten(player, "a")

		local notFollowing = CompanionServerService:UnfollowKitten(player, "b")
		local stopped = CompanionServerService:UnfollowKitten(player, "a")

		expect(notFollowing).toBe(false)
		expect(stopped).toBe(true)
		expect(jobOf(player, "a")).toBe("Resting")
	end)

	it("describes the follower for other players to draw", function()
		local player = newPlayer()
		local data = DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
		expect(CompanionServerService.getCompanion(data)).toBeNil()

		CompanionServerService:FollowKitten(player, "b")
		local companion = CompanionServerService.getCompanion(
			DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
		)

		expect(companion).never.toBeNil()
		expect((companion :: any).BreedId).toBe("Siamese")
		expect((companion :: any).KittenId).toBe("b")
	end)
end)
