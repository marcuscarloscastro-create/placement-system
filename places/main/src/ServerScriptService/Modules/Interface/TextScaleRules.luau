--!strict

local Module = {}

-- Keeps a panel that grows with the text from outgrowing the screen.
const MAXIMUM_SCALE = 2

--[[
	How much taller than authored text draws under the player's text size
	setting, from the height Roblox measures for text of that size. Roblox gives
	no number for the setting, but at Medium text measures exactly its size, so
	the ratio is the scale. Never below 1.
]]
function Module.fromMeasure(measuredHeight: number, textSize: number): number
	if textSize <= 0 or measuredHeight ~= measuredHeight then
		return 1
	end
	return math.clamp(measuredHeight / textSize, 1, MAXIMUM_SCALE)
end

return Module
