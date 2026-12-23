--!strict
const JestGlobals = require("@game/ServerScriptService/Tests/Packages/JestGlobals")
const afterEach = JestGlobals.afterEach
const describe = JestGlobals.describe
const expect = JestGlobals.expect
const it = JestGlobals.it

const CurrencyNetwork = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyNetwork"
)
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const INCOME_PER_SECOND = 10

local nextUserId = 70000

-- A fresh loaded player who last played `secondsAgo` seconds ago.
local function newPlayer(secondsAgo: number): any
	nextUserId += 1
	const data = PlayerData.new()
	data.LastOnline = os.time() - secondsAgo
	DataSharedService:SetData(nextUserId, data)
	return { UserId = nextUserId }
end

local function dataOf(player: any): PlayerData.PlayerData
	return DataSharedService:GetData(player.UserId) :: PlayerData.PlayerData
end

describe("CurrencyServerService", function()
	afterEach(function()
		CurrencyServerService:SetEnvironment({
			sendOfflinePay = function(player, pay, secondsAway)
				CurrencyNetwork.OfflinePay:FireClient(player, pay, secondsAway)
			end,
		})
	end)

	describe("paying for time away", function()
		it("pays the time away once, however often the player is checked", function()
			local told = 0
			CurrencyServerService:SetEnvironment({
				sendOfflinePay = function()
					told += 1
				end,
			})
			CurrencyServerService:SetIncomeProvider(function()
				return INCOME_PER_SECOND
			end)
			local player = newPlayer(600)

			CurrencyServerService:PayOfflineEarnings(player)
			const coinsAfterFirst = dataOf(player).Coins
			CurrencyServerService:PayOfflineEarnings(player)

			expect(coinsAfterFirst > PlayerData.STARTING_COINS).toBe(true)
			expect(dataOf(player).Coins).toBe(coinsAfterFirst)
			expect(told).toBe(1)
			CurrencyServerService:SetIncomeProvider(function()
				return 0
			end)
		end)

		it("pays a first visit nothing but still starts the player's clock", function()
			CurrencyServerService:SetIncomeProvider(function()
				return INCOME_PER_SECOND
			end)
			local player = newPlayer(0)
			DataSharedService:UpdateData(player.UserId, function(current)
				const nextData = table.clone(current)
				nextData.LastOnline = 0
				return nextData
			end)

			CurrencyServerService:PayOfflineEarnings(player)

			expect(dataOf(player).Coins).toBe(PlayerData.STARTING_COINS)
			expect(dataOf(player).LastOnline > 0).toBe(true)
			CurrencyServerService:SetIncomeProvider(function()
				return 0
			end)
		end)
	end)

	describe("keeping the online stamp", function()
		it("moves a settled player's LastOnline forward as they play", function()
			local player = newPlayer(0)
			CurrencyServerService:PayOfflineEarnings(player)
			const stamped = dataOf(player).LastOnline

			CurrencyServerService:KeepOnlineStamp(player, stamped + 5)
			const soon = dataOf(player).LastOnline
			CurrencyServerService:KeepOnlineStamp(player, stamped + 600)

			expect(soon).toBe(stamped)
			expect(dataOf(player).LastOnline).toBe(stamped + 600)
		end)

		it("leaves a player whose time away isn't paid yet alone", function()
			local player = newPlayer(3600)
			const before = dataOf(player).LastOnline

			CurrencyServerService:KeepOnlineStamp(player, os.time() + 600)

			expect(dataOf(player).LastOnline).toBe(before)
		end)
	end)

	describe("announcing coin moves", function()
		const moves: { CurrencyServerService.CoinMove } = {}
		CurrencyServerService:OnCoinsMoved(function(move)
			table.insert(moves, move)
		end)

		it("tells listeners what an earn or a spend was for and the balance after", function()
			table.clear(moves)
			local player = newPlayer(0)

			CurrencyServerService:AddCoins(player, 40, { Reason = "DailyReward" })
			CurrencyServerService:TrySpend(player, 30, { Reason = "Egg", Item = "Common" })

			expect(#moves).toBe(2)
			expect(moves[1].Flow).toBe("Source")
			expect(moves[1].Reason).toBe("DailyReward")
			expect(moves[2].Flow).toBe("Sink")
			expect(moves[2].Item).toBe("Common")
			expect(moves[2].Balance).toBe(PlayerData.STARTING_COINS + 10)
		end)

		it("announces nothing for a spend the player can't afford", function()
			table.clear(moves)
			local player = newPlayer(0)

			const spent = CurrencyServerService:TrySpend(
				player,
				PlayerData.STARTING_COINS + 1,
				{ Reason = "Egg" }
			)

			expect(spent).toBe(false)
			expect(#moves).toBe(0)
		end)
	end)
end)
