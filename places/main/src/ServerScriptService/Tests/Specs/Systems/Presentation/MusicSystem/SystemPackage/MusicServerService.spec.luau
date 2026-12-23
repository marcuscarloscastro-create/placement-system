--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const MusicServerService = require(
	"@game/ServerScriptService/Modules/Systems/Presentation/MusicSystem/SystemPackage/MusicServerService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

local nextUserId = 97000

local function newPlayer(): any
	nextUserId += 1
	DataSharedService:SetData(nextUserId, PlayerData.new())
	return { UserId = nextUserId }
end

local function isMuted(player: any): boolean
	return (DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData).MusicMuted
end

describe("MusicServerService", function()
	it("saves the player's choice to mute and to unmute", function()
		const player = newPlayer()

		const muted = MusicServerService:SetMuted(player, true)
		const mutedState = isMuted(player)
		const unmuted = MusicServerService:SetMuted(player, false)

		expect(muted).toBe(true)
		expect(mutedState).toBe(true)
		expect(unmuted).toBe(true)
		expect(isMuted(player)).toBe(false)
	end)

	it.each({ "yes" :: any, 1, 0 })("refuses a value that isn't a boolean", function(value)
		const player = newPlayer()

		const saved = MusicServerService:SetMuted(player, value)

		expect(saved).toBe(false)
		expect(isMuted(player)).toBe(false)
	end)
end)
