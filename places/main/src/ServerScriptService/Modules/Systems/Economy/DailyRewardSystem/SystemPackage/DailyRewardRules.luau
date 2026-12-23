--!strict

const EggCatalog =
	require("@game/ServerScriptService/Modules/Systems/Gameplay/EggSystem/SystemPackage/EggCatalog")
const DailyRewardCatalog = require("./DailyRewardCatalog")

-- What the rules read of a player's data.
export type ClaimState = {
	-- The UTC day number of the last claim, or 0 before the first.
	LastDailyClaimDay: number,
	-- How many rewards the player has claimed in all.
	DailyClaims: number,
	Eggs: { [string]: unknown },
}

export type Status = {
	-- The step of the cycle the next claim gives, 1 to CYCLE_LENGTH.
	Step: number,
	Reward: DailyRewardCatalog.Reward,
	-- Why nothing can be claimed now, or nil when it can.
	Block: ("ClaimedToday" | "BagFull")?,
	SecondsUntilNextDay: number,
}

local Module = {}

Module.SECONDS_PER_DAY = 86400

-- Days change at midnight UTC, the same moment for every player.
function Module.getDay(unixSeconds: number): number
	return math.floor(unixSeconds / Module.SECONDS_PER_DAY)
end

function Module.getStatus(state: ClaimState, now: number): Status
	const day = Module.getDay(now)
	const step = state.DailyClaims % DailyRewardCatalog.CYCLE_LENGTH + 1
	const reward = DailyRewardCatalog.getReward(step)

	local block: ("ClaimedToday" | "BagFull")? = nil
	if state.LastDailyClaimDay >= day then
		block = "ClaimedToday"
	elseif reward.Kind == "Egg" then
		local eggCount = 0
		for _ in state.Eggs do
			eggCount += 1
		end
		if eggCount >= EggCatalog.MAX_EGGS then
			block = "BagFull"
		end
	end

	return {
		Step = step,
		Reward = reward,
		Block = block,
		SecondsUntilNextDay = (day + 1) * Module.SECONDS_PER_DAY - now,
	}
end

return Module
