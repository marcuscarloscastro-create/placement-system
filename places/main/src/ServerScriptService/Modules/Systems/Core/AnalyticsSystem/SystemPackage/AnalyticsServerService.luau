--!strict

const AnalyticsService = game:GetService("AnalyticsService")
const Players = game:GetService("Players")
const RunService = game:GetService("RunService")

const AnalyticsRules = require("./AnalyticsRules")
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)

-- Seconds between sending the income that built up, so a cafe earning every
-- second doesn't send an event every second.
const FLUSH_SECONDS = 60
const CURRENCY_NAME = "Coins"

export type CoinMove = {
	Flow: "Source" | "Sink",
	Amount: number,
	-- The player's coins after the move.
	Balance: number,
	-- A name from Enum.AnalyticsEconomyTransactionType, or the game's own.
	TransactionType: string,
	ItemSku: string,
	-- Whether to add it to the next flush instead of sending it now.
	Batch: boolean,
}

--[[
	What the service sends out, so a spec can stand in for Roblox's analytics.
]]
export type Environment = {
	logOnboardingStep: (player: Player, step: number, name: string) -> (),
	logEconomy: (
		player: Player,
		flow: "Source" | "Sink",
		amount: number,
		balance: number,
		transactionType: string,
		itemSku: string
	) -> (),
}

local Module = {}

local environment: Environment = {
	logOnboardingStep = function(player, step, name)
		AnalyticsService:LogOnboardingFunnelStepEvent(player, step, name)
	end,
	logEconomy = function(player, flow, amount, balance, transactionType, itemSku)
		AnalyticsService:LogEconomyEvent(
			player,
			if flow == "Source"
				then Enum.AnalyticsEconomyFlowType.Source
				else Enum.AnalyticsEconomyFlowType.Sink,
			CURRENCY_NAME,
			amount,
			balance,
			transactionType,
			itemSku
		)
	end,
}

-- Swaps in another environment. Only a spec does this.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
end

-- Batched moves waiting to be sent, by player and then by what they were.
const batches: { [Player]: { [string]: CoinMove }? } = {}

--[[
	Logs that the player reached a step of the new-player funnel. Each step is
	logged once per player ever: the furthest one reached is saved with their
	data. A step skipped over counts as reached by Roblox's charts.
]]
function Module:ReachStep(player: Player, step: number)
	const data = DataSharedService:GetData(player.UserId)
	if not data or step <= data.FunnelStep then
		return
	end
	DataSharedService:UpdateData(player.UserId, function(current)
		if step <= current.FunnelStep then
			return current
		end
		const nextData = table.clone(current)
		nextData.FunnelStep = step
		return nextData
	end)
	environment.logOnboardingStep(player, step, AnalyticsRules.getStepName(step))
end

--[[
	Logs coins coming in or going out. A batched move waits for FlushBatches
	and is sent with the others of its kind as one event.
]]
function Module:LogCoinMove(player: Player, move: CoinMove)
	if not move.Batch then
		environment.logEconomy(
			player,
			move.Flow,
			move.Amount,
			move.Balance,
			move.TransactionType,
			move.ItemSku
		)
		return
	end
	const playerBatches = batches[player] or {}
	batches[player] = playerBatches
	const key = `{move.Flow}|{move.TransactionType}|{move.ItemSku}`
	const waiting = playerBatches[key]
	if waiting then
		playerBatches[key] = {
			Flow = move.Flow,
			Amount = waiting.Amount + move.Amount,
			Balance = move.Balance,
			TransactionType = move.TransactionType,
			ItemSku = move.ItemSku,
			Batch = true,
		}
	else
		playerBatches[key] = move
	end
end

-- Sends the player's waiting batched moves, one event for each kind.
function Module:FlushBatches(player: Player)
	const playerBatches = batches[player]
	batches[player] = nil
	if not playerBatches then
		return
	end
	for _, move in playerBatches do
		environment.logEconomy(
			player,
			move.Flow,
			move.Amount,
			move.Balance,
			move.TransactionType,
			move.ItemSku
		)
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	Players.PlayerRemoving:Connect(function(player)
		Module:FlushBatches(player)
	end)
	task.spawn(function()
		while true do
			task.wait(FLUSH_SECONDS)
			for _, player in Players:GetPlayers() do
				Module:FlushBatches(player)
			end
		end
	end)
end

return Module
