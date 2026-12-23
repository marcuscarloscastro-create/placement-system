--!strict

export type Candidate = {
	-- Where the button's top-left corner is on screen.
	Position: Vector2,
	IsVisible: boolean,
	IsSelectable: boolean,
}

local Module = {}

-- Buttons whose tops differ by less than this count as one row.
const ROW_TOLERANCE = 12

--[[
	Which button a controller should start on: the left-most one in the top row
	of those a player can see and select. Returns its index, or nil when none
	qualifies.
]]
function Module.pickDefault(candidates: { Candidate }): number?
	local topY = math.huge
	for _, candidate in candidates do
		if candidate.IsVisible and candidate.IsSelectable then
			topY = math.min(topY, candidate.Position.Y)
		end
	end

	local best: number? = nil
	local bestX = math.huge
	for index, candidate in candidates do
		const isInTopRow = candidate.Position.Y <= topY + ROW_TOLERANCE
		if candidate.IsVisible and candidate.IsSelectable and isInTopRow then
			if candidate.Position.X < bestX then
				best = index
				bestX = candidate.Position.X
			end
		end
	end
	return best
end

return Module
