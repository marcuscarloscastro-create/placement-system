--!strict

local Module = {}

-- How many milestones a player who served this many customers has reached,
-- given the customers each one takes.
function Module.reachedCount(thresholds: { number }, served: number): number
	local count = 0
	for _, threshold in thresholds do
		if served >= threshold then
			count += 1
		end
	end
	return count
end

return Module
