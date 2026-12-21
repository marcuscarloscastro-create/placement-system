--!strict

const OFFLINE_SHARE = 0.25
const MAX_OFFLINE_SECONDS = 2 * 60 * 60

local Module = {}

--[[
	Coins earned while away: a share of the normal rate, for at most the
	capped time. A clock that ran backwards pays nothing.
]]
function Module.getOfflinePay(incomePerSecond: number, secondsAway: number): number
	const seconds = math.clamp(secondsAway, 0, MAX_OFFLINE_SECONDS)
	return math.floor(incomePerSecond * OFFLINE_SHARE * seconds)
end

return Module
