--!strict

const BASE_INCOME_PER_SECOND = 5
-- Share of the order price tipped per point of the serving kitten's cuteness.
const TIP_SHARE_PER_CUTENESS = 0.05

local Module = {}

function Module.getIncomePerSecond(cutenessOfWorkingKittens: { number }): number
	local income = BASE_INCOME_PER_SECOND
	for _, cuteness in cutenessOfWorkingKittens do
		income += cuteness
	end
	return income
end

-- Whole coins, rounded to the nearest.
function Module.getTip(orderPrice: number, cuteness: number): number
	return math.floor(orderPrice * cuteness * TIP_SHARE_PER_CUTENESS + 0.5)
end

return Module
