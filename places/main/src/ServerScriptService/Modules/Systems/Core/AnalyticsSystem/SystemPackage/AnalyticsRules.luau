--!strict

const PlayerData = require("@game/ServerScriptService/Modules/Data/PlayerData")

type PlayerData = PlayerData.PlayerData

local Module = {}

-- The new-player funnel, in order. Step 4 isn't in the player's data: it is
-- logged when they first spend coins.
const STEP_NAMES = { "Joined", "First kitten", "First kitten at work", "First coins spent" }

Module.SPENT_COINS_STEP = 4

function Module.getStepName(step: number): string
	return STEP_NAMES[step] or `Step {step}`
end

-- The furthest funnel step a player's saved data shows they have reached.
function Module.getStepProvedBy(data: PlayerData): number
	local step = 1
	for _, kitten in data.Kittens do
		step = math.max(step, 2)
		if kitten and kitten.Job == "Working" then
			return 3
		end
	end
	return step
end

return Module
