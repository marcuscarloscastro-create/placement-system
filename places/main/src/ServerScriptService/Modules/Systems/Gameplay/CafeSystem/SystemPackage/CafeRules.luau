--!strict

const BASE_INCOME_PER_SECOND = 5
-- Share of the order price tipped per point of the serving kitten's cuteness.
const TIP_SHARE_PER_CUTENESS = 0.05

local Module = {}

--[[
	Coins a second: a base plus every working kitten's cuteness, times the
	cafe's decor multiplier (1 when it has none).
]]
function Module.getIncomePerSecond(
	cutenessOfWorkingKittens: { number },
	decorMultiplier: number?
): number
	local income = BASE_INCOME_PER_SECOND
	for _, cuteness in cutenessOfWorkingKittens do
		income += cuteness
	end
	return income * (decorMultiplier or 1)
end

-- Whole coins, rounded to the nearest.
function Module.getTip(orderPrice: number, cuteness: number): number
	return math.floor(orderPrice * cuteness * TIP_SHARE_PER_CUTENESS + 0.5)
end

return Module
