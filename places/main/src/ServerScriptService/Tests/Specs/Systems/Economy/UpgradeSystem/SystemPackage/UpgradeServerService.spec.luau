--!strict

const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")
const UpgradeCatalog = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeCatalog"
)
const UpgradeServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/UpgradeSystem/SystemPackage/UpgradeServerService"
)

const TOP_SEAT_LEVEL = (UpgradeCatalog.getUpgrade("Seats") :: UpgradeCatalog.UpgradeInfo).MaxLevel

local nextUserId = 90000

-- A fresh loaded player for each test, so no test sees another's data.
local function newPlayer(edit: ((PlayerData.PlayerData) -> ())?): any
	nextUserId += 1
	const data = PlayerData.new()
	if edit then
		edit(data)
	end
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("UpgradeServerService", function()
	it("buying an upgrade takes its cost and raises its level", function()
		local player = newPlayer(function(data)
			data.Coins = 1000
		end)

		local bought = UpgradeServerService:BuyUpgrade(player, "Houses")

		expect(bought).toBe(true)
		expect(dataOf(player).HouseCount).toBe(2)
		expect(dataOf(player).Coins).toBe(600)
	end)

	it.each({
		{ Case = "can't afford it", Coins = 100, Request = "Houses" :: any },
		{ Case = "is at the top level", Coins = 999999, Request = "Seats" :: any },
		{
			Case = "asks for an unknown upgrade",
			Upgrade = "Houses",
			Coins = 999999,
			Request = "Wings",
		},
		{
			Case = "sends something that isn't a name",
			Upgrade = "Houses",
			Coins = 999999,
			Request = 7,
		},
	})("a player who $Case changes nothing", function(row)
		local player = newPlayer(function(data)
			data.Coins = row.Coins
			data.SeatCount = TOP_SEAT_LEVEL
		end)

		local bought = UpgradeServerService:BuyUpgrade(player, row.Request)

		expect(bought).toBe(false)
		expect(dataOf(player).Coins).toBe(row.Coins)
		expect(dataOf(player).HouseCount).toBe(1)
		expect(dataOf(player).SeatCount).toBe(TOP_SEAT_LEVEL)
	end)
end)
