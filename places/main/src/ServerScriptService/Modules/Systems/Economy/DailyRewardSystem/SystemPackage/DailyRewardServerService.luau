--!strict

const CurrencyServerService = require(
	"@game/ServerScriptService/Modules/Systems/Economy/CurrencySystem/SystemPackage/CurrencyServerService"
)
const DailyRewardNetwork = require("./DailyRewardNetwork")
const DailyRewardRules = require("./DailyRewardRules")
const DataSharedService = require(
	"@game/ServerScriptService/Modules/Systems/Core/DataSystem/SystemPackage/DataSharedService"
)
const EggTypes =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggTypes")

local Module = {}

--[[
	Gives the player today's reward, at the time given in Unix seconds. Returns
	false, changing nothing, when they already claimed today or the reward is
	an egg and their bag is full.
]]
function Module:ClaimAt(player: Player, now: number): boolean
	const data = DataSharedService:GetData(player.UserId)
	if not data then
		return false
	end
	const status = DailyRewardRules.getStatus(data, now)
	if status.Block then
		return false
	end
	const reward = status.Reward

	local egg: EggTypes.Egg? = nil
	if reward.Kind == "Egg" then
		egg = { Id = DataSharedService:TakeNextId(player.UserId) :: string, Tier = reward.Tier }
	end
	const claimed = DataSharedService:UpdateData(player.UserId, function(current)
		const nextData = table.clone(current)
		nextData.LastDailyClaimDay = DailyRewardRules.getDay(now)
		nextData.DailyClaims = current.DailyClaims + 1
		if egg then
			nextData.Eggs = table.clone(current.Eggs)
			nextData.Eggs[egg.Id] = egg
		end
		return nextData
	end)
	if claimed and reward.Kind == "Coins" then
		CurrencyServerService:AddCoins(player, reward.Amount, { Reason = "DailyReward" })
	end
	return claimed
end

function Module:Init()
	DailyRewardNetwork.Claim.OnServerInvoke = function(player)
		return Module:ClaimAt(player, os.time())
	end
end

return Module
