--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const CurrencyNetwork = require("./CurrencyNetwork")
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const OfflineRules = require("./OfflineRules")
const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

const INCOME_INTERVAL = 1

type PlayerData = PlayerData.PlayerData

local Module = {}

local incomeProvider: (PlayerData) -> number = function(_data)
	return 0
end

--[[
	Sets how many coins a second a player's data earns. The game's cafe
	mediator provides it, so currency needn't know how a cafe earns.
]]
function Module:SetIncomeProvider(provider: (PlayerData) -> number)
	incomeProvider = provider
end

function Module:GetIncomePerSecond(player: Player): number
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return 0
	end
	return incomeProvider(data)
end

--[[
	Adds coins. Returns false, adding nothing, when the player's data isn't
	loaded or the amount isn't a positive whole number.
]]
function Module:AddCoins(player: Player, amount: number): boolean
	if amount ~= math.floor(amount) or amount <= 0 then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(data)
		const nextData = table.clone(data)
		nextData.Coins = data.Coins + amount
		return nextData
	end)
end

--[[
	Takes coins only if the player has enough. Returns whether it did.
]]
function Module:TrySpend(player: Player, amount: number): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or amount < 0 or data.Coins < amount then
		return false
	end
	return DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Coins = current.Coins - amount
		return nextData
	end)
end

--[[
	Pays a returning player for their time away and tells their client.
	First visits pay nothing.
]]
function Module:PayOfflineEarnings(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data or data.LastOnline <= 0 then
		return
	end
	const secondsAway = os.time() - data.LastOnline
	const pay = OfflineRules.getOfflinePay(incomeProvider(data), secondsAway)
	if pay > 0 and Module:AddCoins(player, pay) then
		CurrencyNetwork.OfflinePay:FireClient(player, pay, secondsAway)
	end
end

local function payIncome()
	for _, player in Players:GetPlayers() do
		const income = Module:GetIncomePerSecond(player)
		if income > 0 then
			Module:AddCoins(player, math.floor(income * INCOME_INTERVAL))
		end
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	task.spawn(function()
		while true do
			task.wait(INCOME_INTERVAL)
			payIncome()
		end
	end)
end

return Module
