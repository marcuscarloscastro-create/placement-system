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
-- How often a player's LastOnline moves forward while they play. A crash
-- loses at most this much of the time they were here.
const ONLINE_STAMP_SECONDS = 60

type PlayerData = PlayerData.PlayerData

-- Why coins moved, for whoever listens to OnCoinsMoved.
export type CoinOptions = {
	-- What kind of move it is, such as "Income" or "Egg".
	Reason: string,
	-- The thing it was for, such as an egg tier or an upgrade.
	Item: string?,
}

export type CoinMove = {
	Player: Player,
	Flow: "Source" | "Sink",
	Amount: number,
	-- The player's coins after the move.
	Balance: number,
	Reason: string,
	Item: string?,
}

--[[
	What the service does outside its own data, so a spec can stand in for it.
]]
export type Environment = {
	-- Tells the player's client what the time away paid.
	sendOfflinePay: (player: Player, pay: number, secondsAway: number) -> (),
}

local Module = {}

local environment: Environment = {
	sendOfflinePay = function(player, pay, secondsAway)
		CurrencyNetwork.OfflinePay:FireClient(player, pay, secondsAway)
	end,
}

-- Swaps in another environment. Only a spec does this.
function Module:SetEnvironment(replacement: Environment)
	environment = replacement
end

const moveListeners: { (CoinMove) -> () } = {}

--[[
	Calls the callback after coins are added or spent, with why. A move that
	was refused doesn't call it.
]]
function Module:OnCoinsMoved(callback: (CoinMove) -> ())
	table.insert(moveListeners, callback)
end

local function announce(
	player: Player,
	flow: "Source" | "Sink",
	amount: number,
	options: CoinOptions?
)
	if not options then
		return
	end
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return
	end
	const move: CoinMove = {
		Player = player,
		Flow = flow,
		Amount = amount,
		Balance = data.Coins,
		Reason = options.Reason,
		Item = options.Item,
	}
	for _, callback in moveListeners do
		callback(move)
	end
end

-- Players whose time away is settled, so their LastOnline now means "here".
const settledPlayers: { [number]: true? } = {}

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
function Module:AddCoins(player: Player, amount: number, options: CoinOptions?): boolean
	if amount ~= math.floor(amount) or amount <= 0 then
		return false
	end
	const added = DataSharedService:UpdateData(player.UserId, function(data)
		const nextData = table.clone(data)
		nextData.Coins = data.Coins + amount
		return nextData
	end)
	if added then
		announce(player, "Source", amount, options)
	end
	return added
end

--[[
	Takes coins only if the player has enough. Returns whether it did.
]]
function Module:TrySpend(player: Player, amount: number, options: CoinOptions?): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data or amount < 0 or data.Coins < amount then
		return false
	end
	const spent = DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.Coins = current.Coins - amount
		return nextData
	end)
	if spent then
		announce(player, "Sink", amount, options)
	end
	return spent
end

local function stampOnline(player: Player, now: number)
	DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.LastOnline = now
		return nextData
	end)
end

--[[
	Moves LastOnline forward for a player whose time away was already paid,
	once it is ONLINE_STAMP_SECONDS old. `now` is in Unix seconds.
]]
function Module:KeepOnlineStamp(player: Player, now: number)
	const data = DataSharedService:GetData(player.UserId)
	if not data or not settledPlayers[player.UserId] then
		return
	end
	if now - data.LastOnline >= ONLINE_STAMP_SECONDS then
		stampOnline(player, now)
	end
end

--[[
	Pays a returning player for their time away and tells their client.
	First visits pay nothing. The time away is paid once: LastOnline is moved
	to now, and kept moving while they play, because it is only written when a
	session ends cleanly. After a crash it would otherwise still hold the end of
	the session before, and the next join would pay that time again.
]]
function Module:PayOfflineEarnings(player: Player)
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return
	end
	const now = os.time()
	const secondsAway = now - data.LastOnline
	const pay = if data.LastOnline <= 0
		then 0
		else OfflineRules.getOfflinePay(incomeProvider(data), secondsAway)
	settledPlayers[player.UserId] = true
	stampOnline(player, now)
	if pay > 0 and Module:AddCoins(player, pay, { Reason = "OfflinePay" }) then
		environment.sendOfflinePay(player, pay, secondsAway)
	end
end

local function payIncome()
	for _, player in Players:GetPlayers() do
		const income = Module:GetIncomePerSecond(player)
		if income > 0 then
			Module:AddCoins(player, math.floor(income * INCOME_INTERVAL), { Reason = "Income" })
		end
		Module:KeepOnlineStamp(player, os.time())
	end
end

function Module:Start()
	if not RunService:IsRunning() then
		return
	end
	Players.PlayerRemoving:Connect(function(player)
		settledPlayers[player.UserId] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(INCOME_INTERVAL)
			payIncome()
		end
	end)
end

return Module
