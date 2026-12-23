--!strict

const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const Charm = require("@game/ReplicatedStorage/Packages/Charm")
const AnalyticsRules = require(
	"@game/ServerScriptService/Modules/Systems/Core/AnalyticsSystem/SystemPackage/AnalyticsRules"
)
const AnalyticsServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/AnalyticsSystem/SystemPackage/AnalyticsServerService"
)
const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DataServerService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataServerService"
)
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)

-- How each reason coins move for becomes an economy transaction type, and
-- whether it happens so often it is sent in batches. A name from
-- Enum.AnalyticsEconomyTransactionType shows up in Roblox's own charts.
const TRANSACTIONS = {
	Income = { Type = "Gameplay", Batch = true },
	OfflinePay = { Type = "TimedReward", Batch = false },
	DailyReward = { Type = "TimedReward", Batch = false },
	Egg = { Type = "Shop", Batch = false },
	Upgrade = { Type = "Shop", Batch = false },
	Cosmetic = { Type = "Shop", Batch = false },
}

const SKU_FOR_REASON = {
	Income = "CafeIncome",
	OfflinePay = "OfflinePay",
	DailyReward = "DailyReward",
}

local Module = {}

local function onCoinsMoved(move: CurrencyServerService.CoinMove)
	const transaction = TRANSACTIONS[move.Reason :: "Income"]
	if not transaction then
		return
	end
	const sku = if move.Item
		then `{move.Reason}_{move.Item}`
		else SKU_FOR_REASON[move.Reason :: "Income"]
	AnalyticsServerService:LogCoinMove(move.Player, {
		Flow = move.Flow,
		Amount = move.Amount,
		Balance = move.Balance,
		TransactionType = transaction.Type,
		ItemSku = sku or move.Reason,
		Batch = transaction.Batch,
	})
	if move.Flow == "Sink" then
		AnalyticsServerService:ReachStep(move.Player, AnalyticsRules.SPENT_COINS_STEP)
	end
end

function Module:Init()
	if not RunService:IsRunning() then
		return
	end
	CurrencyServerService:OnCoinsMoved(onCoinsMoved)
	DataServerService:OnDataLoaded(function(player)
		AnalyticsServerService:ReachStep(player, 1)
	end)
	-- The first kitten and the first kitten at work are read from the data
	-- itself, wherever in the game they come from.
	Charm.subscribe(DataSharedService.getAllData, function(all)
		for _, player in Players:GetPlayers() do
			const data = all[player.UserId]
			if data and data.FunnelStep < AnalyticsRules.SPENT_COINS_STEP then
				const step = AnalyticsRules.getStepProvedBy(data)
				if step > data.FunnelStep then
					-- Saving the step changes the data, so it waits for this change to finish.
					task.defer(
						AnalyticsServerService.ReachStep,
						AnalyticsServerService,
						player,
						step
					)
				end
			end
		end
	end)
end

return Module
